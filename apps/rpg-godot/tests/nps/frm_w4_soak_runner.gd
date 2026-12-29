extends Node

const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
## Repeat existing NPS stages and verify cleanup; optionally hold a timed soak.

var _failures: Array[String] = []
var _bound_min_frame_usec := 2147483647
var _bound_max_frame_usec := 0
var _bound_frame_samples := 0
var _bound_min_process_usec := 2147483647
var _bound_max_process_usec := 0
var _bound_min_memory_bytes := 9223372036854775807
var _bound_max_memory_bytes := 0
var _bound_peak_nodes := 0
var _bound_peak_active_audio := 0
var _bound_conductor: NPSConductor
var _bound_measurement_active := false
var _sample_metrics := false
var _raw_frame_usec: Array[int] = []
var _raw_process_usec: Array[int] = []
var _raw_memory_bytes: Array[int] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _process(delta: float) -> void:
	if not _bound_measurement_active:
		return
	var frame_usec := maxi(0, roundi(delta * 1000000.0))
	_bound_min_frame_usec = mini(_bound_min_frame_usec, frame_usec)
	_bound_max_frame_usec = maxi(_bound_max_frame_usec, frame_usec)
	_bound_frame_samples += 1
	if _sample_metrics:
		_raw_frame_usec.append(frame_usec)
		_raw_process_usec.append(roundi(Performance.get_monitor(Performance.TIME_PROCESS) * 1000000.0))
		_raw_memory_bytes.append(int(Performance.get_monitor(Performance.MEMORY_STATIC)))
	_record_bound_sample()

func _run() -> void:
	var soak_seconds := 0
	var mode := "legacy"
	var requested_cycles := 20
	for argument in OS.get_cmdline_user_args():
		if argument == "sample_metrics=true":
			_sample_metrics = true
		if argument.begins_with("soak_seconds="):
			soak_seconds = maxi(0, argument.trim_prefix("soak_seconds=").to_int())
		elif argument.begins_with("mode="):
			mode = argument.trim_prefix("mode=")
		elif argument.begins_with("cycles="):
			requested_cycles = clampi(argument.trim_prefix("cycles=").to_int(), 1, 200)
	if mode == "bound":
		await _run_bound_soak(requested_cycles)
		return
	var target_cycles := 12 if soak_seconds <= 0 else 2147483647
	var started_msec := Time.get_ticks_msec()
	var baseline_nodes := _count_nodes(get_tree().root)
	var baseline_audio := _count_audio_nodes(get_tree().root)
	var max_nodes := baseline_nodes
	var max_audio := baseline_audio
	var max_cycle_msec := 0
	var cycles := 0
	var deadline_msec := started_msec + soak_seconds * 1000
	while cycles < target_cycles:
		if soak_seconds > 0 and Time.get_ticks_msec() >= deadline_msec:
			break
		var cycle_started := Time.get_ticks_msec()
		var is_trial := cycles % 2 == 1
		var scene_path := "res://scenes/nps/frm_qixuan_admission_trial.tscn" if is_trial else "res://scenes/nps/frm_departure_from_home.tscn"
		var event_id := "frm_event_qixuan_admission_trial" if is_trial else "frm_event_departure_from_home"
		var packed := load(scene_path) as PackedScene
		if packed == null:
			_failures.append("scene_load:%s" % scene_path.get_file())
			break
		var stage := packed.instantiate() as NPSStage
		if stage == null:
			_failures.append("stage_contract:%s" % scene_path.get_file())
			break
		add_child(stage)
		stage.prepare({"event_id": event_id, "token": "w4-soak:%d" % cycles}, null, {})
		await get_tree().process_frame
		if stage.state != "ready":
			_failures.append("stage_prepare:%s:%s" % [event_id, stage.state])
			stage.queue_free()
			break
		stage.play_stage()
		stage.skip_stage()
		if stage.state != "skipped":
			_failures.append("stage_skip:%s:%s" % [event_id, stage.state])
		stage.cleanup_stage()
		stage.queue_free()
		await get_tree().process_frame
		await get_tree().process_frame
		cycles += 1
		var node_count := _count_nodes(get_tree().root)
		var audio_count := _count_audio_nodes(get_tree().root)
		max_nodes = maxi(max_nodes, node_count)
		max_audio = maxi(max_audio, audio_count)
		max_cycle_msec = maxi(max_cycle_msec, Time.get_ticks_msec() - cycle_started)
		if node_count > baseline_nodes or audio_count > baseline_audio:
			_failures.append("cleanup_growth:cycle=%d:nodes=%d/%d:audio=%d/%d" % [cycles, node_count, baseline_nodes, audio_count, baseline_audio])
			break
		if soak_seconds > 0:
			if cycles % 60 == 0:
				print("W4_SOAK_PROGRESS seconds=", (Time.get_ticks_msec() - started_msec) / 1000.0, " cycles=", cycles, " nodes=", node_count, " audio=", audio_count)
			await get_tree().create_timer(1.0, true, false, true).timeout
	var elapsed_msec := Time.get_ticks_msec() - started_msec
	print("W4_SOAK_RESULT cycles=", cycles, " seconds=", elapsed_msec / 1000.0, " nodes_baseline=", baseline_nodes, " nodes_max=", max_nodes, " nodes_final=", _count_nodes(get_tree().root), " audio_baseline=", baseline_audio, " audio_max=", max_audio, " audio_final=", _count_audio_nodes(get_tree().root), " max_cycle_ms=", max_cycle_msec, " failed=", _failures.size())
	for failure in _failures:
		push_error("W4_SOAK_FAIL " + failure)
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	get_tree().quit(0 if _failures.is_empty() else 2)

func _count_nodes(node: Node) -> int:
	var count := 1
	for child in node.get_children():
		count += _count_nodes(child)
	return count

func _count_audio_nodes(node: Node) -> int:
	var count := 1 if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D else 0
	for child in node.get_children():
		count += _count_audio_nodes(child)
	return count

func _run_bound_soak(requested_cycles: int) -> void:
	var previous_save_path := SaveFileManager.test_save_file_path
	SaveFileManager.test_save_file_path = "user://gv001-bound-w4-soak.tres"
	var absolute_save_path := ProjectSettings.globalize_path(SaveFileManager.get_save_file_path())
	if FileAccess.file_exists(SaveFileManager.get_save_file_path()):
		DirAccess.remove_absolute(absolute_save_path)
	_failures.clear()
	_bound_min_frame_usec = 2147483647
	_bound_max_frame_usec = 0
	_bound_frame_samples = 0
	_bound_min_process_usec = 2147483647
	_bound_max_process_usec = 0
	_bound_min_memory_bytes = 9223372036854775807
	_bound_max_memory_bytes = 0
	_bound_peak_nodes = 0
	_bound_peak_active_audio = 0
	var definitions: Array[NPSPerformanceDefinition] = []
	for event_name in ["departure", "assessment"]:
		for edition in ["technical", "replacement"]:
			var path := "res://resources/performances/%s-%s.tres" % [event_name, edition]
			var definition := load(path) as NPSPerformanceDefinition
			if definition == null or not definition.validation_error().is_empty():
				_failures.append("bound_definition_invalid:%s" % path)
				continue
			definitions.append(definition)
	if definitions.size() != 4:
		_failures.append("bound_expected_four_o02_o06_definitions:%d" % definitions.size())
		SaveFileManager.test_save_file_path = previous_save_path
		_finish_bound_soak(requested_cycles, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
		return

	var definition_by_event: Dictionary = {}
	for definition: NPSPerformanceDefinition in definitions:
		if not definition_by_event.has(definition.event_id):
			definition_by_event[definition.event_id] = {}
		definition_by_event[definition.event_id]["replacement" if definition.edition_id.ends_with("replacement-v1") else "technical"] = definition
	_bound_conductor = NPSConductor.new()
	_bound_conductor.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_bound_conductor)
	var warmup_ok := true
	for definition: NPSPerformanceDefinition in definitions:
		_reset_bound_owner(definition.event_id)
		_bound_conductor.set_presentation_context(_bound_context(definition.event_id))
		if not _bound_conductor.begin_bound_catalog_presentation(definition):
			_failures.append("bound_prewarm_begin:%s:%s" % [definition.event_id, definition.edition_id])
			warmup_ok = false
			break
		if not _bound_stage_is_playing(definition, "prewarm"):
			warmup_ok = false
			_bound_conductor.abort_all()
			await _wait_bound_terminal()
			break
		_bound_conductor.skip_all()
		if not await _wait_bound_terminal():
			_failures.append("bound_prewarm_terminal_timeout:%s" % definition.event_id)
			warmup_ok = false
			break
		await _await_bound_frames(3)
	if not warmup_ok:
		_bound_conductor.queue_free()
		await _await_bound_frames(1)
		_bound_conductor = null
		SaveFileManager.test_save_file_path = previous_save_path
		_finish_bound_soak(requested_cycles, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
		return

	var baseline_nodes := _count_nodes(get_tree().root)
	var baseline_active_audio := _count_active_audio_nodes(get_tree().root)
	_bound_min_frame_usec = 2147483647
	_bound_max_frame_usec = 0
	_bound_frame_samples = 0
	_bound_min_process_usec = 2147483647
	_bound_max_process_usec = 0
	_bound_min_memory_bytes = 9223372036854775807
	_bound_max_memory_bytes = 0
	_bound_peak_nodes = baseline_nodes
	_bound_peak_active_audio = baseline_active_audio
	_bound_measurement_active = true
	var completed_cycles := 0
	var aborted_cycles := 0
	var skipped_cycles := 0
	var replayed_cycles := 0
	var min_cycle_usec := 9223372036854775807
	var max_cycle_usec := 0
	_record_bound_sample()
	for cycle in range(requested_cycles):
		var cycle_started := Time.get_ticks_usec()
		var event_id := NPSApprovedEventCatalog.FRM_DEPARTURE if cycle % 2 == 0 else NPSApprovedEventCatalog.FRM_FORMULA_ASSESSMENT
		var editions: Dictionary = definition_by_event[event_id]
		var technical: NPSPerformanceDefinition = editions["technical"]
		var replacement: NPSPerformanceDefinition = editions["replacement"]
		_reset_bound_owner(event_id)
		var owner: SaveFileManager = DataManager.get_file_data()
		if not owner.player_data.is_empty():
			_failures.append("bound_synthetic_owner_has_player_data:cycle=%d" % (cycle + 1))
		_bound_conductor.set_presentation_context(_bound_context(event_id))
		if not _bound_conductor.begin_bound_catalog_presentation(technical):
			_failures.append("bound_begin:cycle=%d:event=%s" % [cycle + 1, event_id])
			break
		if Globals.get_player(1) != null or not owner.player_data.is_empty():
			_failures.append("bound_cycle_claimed_player:cycle=%d" % (cycle + 1))
		if not _bound_stage_is_playing(technical, "cycle_%d" % (cycle + 1)):
			_bound_conductor.abort_all()
			await _wait_bound_terminal()
			break
		_update_bound_peaks()
		_bound_conductor.current.pause_stage()
		if _bound_conductor.current.state != "paused" or not get_tree().paused:
			_failures.append("bound_pause_state:cycle=%d" % (cycle + 1))
		_bound_conductor.current.resume_stage()
		if _bound_conductor.current.state != "playing" or not get_tree().paused:
			_failures.append("bound_resume_state:cycle=%d" % (cycle + 1))
		_update_bound_peaks()

		var should_abort := cycle % 4 == 3
		if should_abort:
			_bound_conductor.abort_all()
			if not await _wait_bound_terminal():
				_failures.append("bound_abort_terminal_timeout:cycle=%d" % (cycle + 1))
				break
			_check_bound_terminal_clean("abort_cycle_%d" % (cycle + 1))
			aborted_cycles += 1
			var activation: Dictionary = owner.nps_activations.get(event_id, {})
			if activation.get("status") != "pending" or NPSOutcomeLedger.new(owner).committed_event_count(event_id) != 0:
				_failures.append("bound_abort_changed_host_outcome:cycle=%d" % (cycle + 1))
			var persisted := SaveFileManager.load_save_file() as SaveFileManager
			var persisted_activation: Dictionary = persisted.nps_activations.get(event_id, {}) if persisted != null else {}
			var persisted_cursor: Dictionary = persisted.nps_presentations.get(event_id, {}) if persisted != null else {}
			if persisted_activation.get("status") != "pending" or persisted_cursor.get("stage_id") != technical.stage_ids[0]:
				_failures.append("bound_abort_not_persisted_for_continue:cycle=%d" % (cycle + 1))
		else:
			_bound_conductor.skip_all()
			if not await _wait_bound_terminal():
				_failures.append("bound_skip_terminal_timeout:cycle=%d" % (cycle + 1))
				break
			_check_bound_terminal_clean("skip_cycle_%d" % (cycle + 1))
			skipped_cycles += 1
			if NPSOutcomeLedger.new(owner).committed_event_count(event_id) != 1:
				_failures.append("bound_skip_not_committed_once:cycle=%d" % (cycle + 1))
			var before_replay := FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path())
			_bound_conductor.set_presentation_context(_bound_context(event_id))
			if not _bound_conductor.replay_bound_catalog_presentation(replacement, event_id):
				_failures.append("bound_replacement_replay_begin:cycle=%d:event=%s" % [cycle + 1, event_id])
				break
			if not _bound_stage_is_playing(replacement, "replacement_cycle_%d" % (cycle + 1)):
				_bound_conductor.abort_all()
				await _wait_bound_terminal()
				break
			_update_bound_peaks()
			_bound_conductor.skip_all()
			if not await _wait_bound_terminal():
				_failures.append("bound_replay_terminal_timeout:cycle=%d" % (cycle + 1))
				break
			_check_bound_terminal_clean("replay_cycle_%d" % (cycle + 1))
			replayed_cycles += 1
			var after_replay := FileAccess.get_file_as_bytes(SaveFileManager.get_save_file_path())
			if before_replay.is_empty() or after_replay != before_replay:
				_failures.append("bound_replacement_replay_mutated_save:cycle=%d" % (cycle + 1))
			if NPSOutcomeLedger.new(owner).committed_event_count(event_id) != 1:
				_failures.append("bound_replay_changed_commit_count:cycle=%d" % (cycle + 1))

		await _await_bound_frames(3)
		completed_cycles += 1
		_update_bound_peaks()
		var node_count := _count_nodes(get_tree().root)
		var active_audio_count := _count_active_audio_nodes(get_tree().root)
		if node_count != baseline_nodes or active_audio_count != baseline_active_audio:
			_failures.append("bound_cleanup_baseline:cycle=%d:nodes=%d/%d:active_audio=%d/%d" % [cycle + 1, node_count, baseline_nodes, active_audio_count, baseline_active_audio])
		var elapsed_cycle_usec := Time.get_ticks_usec() - cycle_started
		min_cycle_usec = mini(min_cycle_usec, elapsed_cycle_usec)
		max_cycle_usec = maxi(max_cycle_usec, elapsed_cycle_usec)
		_record_bound_sample()
	if _bound_conductor.active:
		_bound_conductor.abort_all()
		await _wait_bound_terminal()
	await _await_bound_frames(3)
	var final_nodes := _count_nodes(get_tree().root)
	var final_active_audio := _count_active_audio_nodes(get_tree().root)
	if final_nodes != baseline_nodes or final_active_audio != baseline_active_audio:
		_failures.append("bound_final_cleanup_baseline:nodes=%d/%d:active_audio=%d/%d" % [final_nodes, baseline_nodes, final_active_audio, baseline_active_audio])
	if completed_cycles != requested_cycles:
		_failures.append("bound_incomplete_cycles:%d/%d" % [completed_cycles, requested_cycles])
	_bound_conductor.queue_free()
	await _await_bound_frames(1)
	_bound_measurement_active = false
	_bound_conductor = null
	SaveFileManager.test_save_file_path = previous_save_path
	_finish_bound_soak(requested_cycles, completed_cycles, aborted_cycles, skipped_cycles, replayed_cycles,
		baseline_nodes, final_nodes, baseline_active_audio, final_active_audio,
		min_cycle_usec, max_cycle_usec)

func _reset_bound_owner(event_id: String) -> void:
	DataManager.reset_file_data()
	var owner: SaveFileManager = DataManager.get_file_data()
	owner.game_data = DataGame.new()
	owner.game_data.level = "res://scenes/levels/frm_han_village.tscn" if event_id == NPSApprovedEventCatalog.FRM_DEPARTURE else "res://scenes/levels/frm_shenshou_valley.tscn"
	owner.player_data.clear()
	owner.nps_activations.clear()
	owner.nps_presentations.clear()

func _bound_context(event_id: String) -> Dictionary:
	return {"map_id": "frm_map_rural_village" if event_id == NPSApprovedEventCatalog.FRM_DEPARTURE else "frm_map_shenshou_valley"}

func _bound_stage_is_playing(definition: NPSPerformanceDefinition, label: String) -> bool:
	if _bound_conductor == null or not _bound_conductor.active or _bound_conductor.current == null or _bound_conductor.current.state != "playing":
		_failures.append("bound_stage_not_playing:%s:%s" % [label, definition.event_id])
		return false
	if not get_tree().paused:
		_failures.append("bound_world_not_paused:%s" % label)
		return false
	if not _bound_conductor.current.has_node("TechnicalEdition"):
		_failures.append("bound_stage_missing_edition_caption:%s" % label)
		return false
	var caption := _bound_conductor.current.get_node("TechnicalEdition") as Label
	var media: NPSStageMedia = definition.media[0] as NPSStageMedia if not definition.media.is_empty() else null
	if media == null or not caption.visible or caption.text != media.edition_caption:
		_failures.append("bound_stage_wrong_edition:%s" % label)
		return false
	return true

func _wait_bound_terminal(max_frames: int = 12) -> bool:
	for _frame in range(max_frames):
		if _bound_conductor == null or not _bound_conductor.active:
			return true
		await _await_bound_frame()
	return _bound_conductor == null or not _bound_conductor.active

func _check_bound_terminal_clean(label: String) -> void:
	if _bound_conductor != null and (_bound_conductor.active or _bound_conductor.current != null):
		_failures.append("bound_terminal_kept_stage:%s" % label)
	if get_tree().paused:
		_failures.append("bound_terminal_left_world_paused:%s" % label)

func _await_bound_frames(count: int) -> void:
	for _frame in range(count):
		await _await_bound_frame()

func _await_bound_frame() -> void:
	await get_tree().process_frame
	_record_bound_sample()

func _record_bound_sample() -> void:
	var memory_bytes := int(Performance.get_monitor(Performance.MEMORY_STATIC))
	_bound_min_memory_bytes = mini(_bound_min_memory_bytes, memory_bytes)
	_bound_max_memory_bytes = maxi(_bound_max_memory_bytes, memory_bytes)
	var process_usec := int(round(Performance.get_monitor(Performance.TIME_PROCESS) * 1000000.0))
	_bound_min_process_usec = mini(_bound_min_process_usec, process_usec)
	_bound_max_process_usec = maxi(_bound_max_process_usec, process_usec)

func _count_active_audio_nodes(node: Node) -> int:
	var count := 0
	if node is AudioStreamPlayer and (node as AudioStreamPlayer).playing:
		count = 1
	elif node is AudioStreamPlayer2D and (node as AudioStreamPlayer2D).playing:
		count = 1
	elif node is AudioStreamPlayer3D and (node as AudioStreamPlayer3D).playing:
		count = 1
	for child in node.get_children():
		count += _count_active_audio_nodes(child)
	return count

func _update_bound_peaks() -> void:
	_bound_peak_nodes = maxi(_bound_peak_nodes, _count_nodes(get_tree().root))
	_bound_peak_active_audio = maxi(_bound_peak_active_audio, _count_active_audio_nodes(get_tree().root))

func _finish_bound_soak(requested_cycles: int, completed_cycles: int, aborted_cycles: int, skipped_cycles: int,
		replayed_cycles: int, baseline_nodes: int, final_nodes: int,
		baseline_active_audio: int, final_active_audio: int,
		min_cycle_usec: int = 0, max_cycle_usec: int = 0) -> void:
	if _bound_conductor != null and _bound_conductor.active:
		_failures.append("bound_conductor_still_active_at_exit")
	var failed := _failures.size()
	var min_frame := 0 if _bound_min_frame_usec == 2147483647 else _bound_min_frame_usec
	var min_process := 0 if _bound_min_process_usec == 2147483647 else _bound_min_process_usec
	var min_memory := 0 if _bound_min_memory_bytes == 9223372036854775807 else _bound_min_memory_bytes
	if _sample_metrics:
		print("TYPE_PRODUCTION_METRICS " + JSON.stringify({"frame_usec": _raw_frame_usec,
			"process_usec": _raw_process_usec, "memory_bytes": _raw_memory_bytes,
			"display_server": DisplayServer.get_name(), "cycles": requested_cycles}))
	print("GV001_BOUND_SOAK_RESULT cycles=", requested_cycles, " completed=", completed_cycles,
		" aborted=", aborted_cycles, " skipped=", skipped_cycles, " readonly_replays=", replayed_cycles,
		" failed=", failed, " nodes_baseline=", baseline_nodes, " nodes_max=", _bound_peak_nodes,
		" nodes_final=", final_nodes, " active_audio_baseline=", baseline_active_audio,
		" active_audio_max=", _bound_peak_active_audio, " active_audio_final=", final_active_audio,
		" memory_static_min_bytes=", min_memory, " memory_static_max_bytes=", _bound_max_memory_bytes,
		" memory_static_final_bytes=", int(Performance.get_monitor(Performance.MEMORY_STATIC)),
		" frame_interval_min_usec=", min_frame, " frame_interval_max_usec=", _bound_max_frame_usec,
		" process_time_min_usec=", min_process, " process_time_max_usec=", _bound_max_process_usec,
		" frame_samples=", _bound_frame_samples,
		" cycle_min_usec=", 0 if min_cycle_usec == 9223372036854775807 else min_cycle_usec,
		" cycle_max_usec=", max_cycle_usec)
	for failure in _failures:
		push_error("GV001_BOUND_SOAK_FAIL " + failure)
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	if _sample_metrics:
		# Outside the measured window: allow queued audio releases to drain.
		# Apply this same instrumentation to baseline and candidate measurements.
		await get_tree().create_timer(0.2).timeout
	get_tree().quit(0 if _failures.is_empty() else 2)
