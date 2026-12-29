extends Node

var passed := 0
var failed := 0
var conductor: NPSConductor

class InputLeakProbe extends Node:
	var inventory_events := 0
	func _unhandled_input(event: InputEvent) -> void:
		if event.is_action_pressed("inventory"):
			inventory_events += 1

class RecoveryWorld extends Node:
	var map_id := "frm_map_shenshou_valley"
	var campaign: FRMCampaignState
	var messages: Array[String] = []
	func _show_message(copy: String) -> void:
		messages.append(copy)

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("PERFORMANCE_BINDING_FAIL " + label)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _reset_owner() -> void:
	DataManager.reset_file_data()
	var file: SaveFileManager = DataManager.get_file_data()
	file.game_data = DataGame.new()
	file.game_data.level = "res://scenes/levels/frm_han_village.tscn"

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://gv001-binding-runner.tres"
	_check_exported_profile_contract()
	_check_native_package_entry()
	_check_actual_world_bindings()
	_check_texture_input_contract()
	conductor = NPSConductor.new()
	add_child(conductor)
	_check_binding_event_identity()
	await _check_replay_preserves_current_world()
	var invalid := NPSPerformanceDefinition.new()
	check("unapproved event rejected", invalid.validation_error() == "event_not_approved")
	for name in ["departure", "assessment"]:
		for edition in ["technical", "replacement"]:
			_reset_owner()
			var definition := load("res://resources/performances/%s-%s.tres" % [name, edition]) as NPSPerformanceDefinition
			check(name + " edition validates", definition != null and definition.validation_error().is_empty())
			if definition == null:
				continue
			conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley" if name == "assessment" else "frm_map_rural_village"})
			var started := conductor.begin_bound_catalog_presentation(definition)
			check(name + " binds to actual authored scene", started and conductor.current != null and conductor.current.state == "playing")
			if not started or conductor.current == null:
				continue
			var before_pause := conductor.current.capture_presentation_checkpoint().duplicate(true)
			var input_probe := InputLeakProbe.new()
			input_probe.process_mode = Node.PROCESS_MODE_ALWAYS
			add_child(input_probe)
			var stage_focus: Button = null
			for candidate in conductor.current.find_children("*", "Button", true, false):
				if candidate.is_visible_in_tree() and not candidate.disabled:
					stage_focus = candidate as Button
					stage_focus.grab_focus()
					break
			_send_key(KEY_ESCAPE)
			await get_tree().process_frame
			check(name + " Escape reaches shared presentation pause", conductor.current.state == "paused"
				and conductor.get_node_or_null("PresentationPauseOverlay") != null)
			await get_tree().create_timer(0.08, true).timeout
			check(name + " paused presentation keeps stable cue", conductor.current.capture_presentation_checkpoint() == before_pause)
			_send_key(KEY_ENTER)
			await get_tree().process_frame
			check(name + " resume key is consumed without advancing story", conductor.current.state == "playing"
				and conductor.current.capture_presentation_checkpoint() == before_pause
				and conductor.get_node_or_null("PresentationPauseOverlay") == null)
			check(name + " pause restores the previously focused stage control", stage_focus != null and get_viewport().gui_get_focus_owner() == stage_focus)
			await get_tree().process_frame
			var pause_control := conductor.get_node("PresentationPause") as Button
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.position = pause_control.get_global_rect().get_center()
			click.global_position = click.position
			click.pressed = true
			get_viewport().push_input(click, true)
			click = click.duplicate() as InputEventMouseButton
			click.pressed = false
			get_viewport().push_input(click, true)
			await get_tree().process_frame
			check(name + " mouse pause opens modal without stealing stage focus", conductor.current.state == "paused")
			for mapped_event in InputMap.action_get_events("inventory"):
				if mapped_event is InputEventJoypadButton:
					var joy := mapped_event.duplicate() as InputEventJoypadButton
					joy.pressed = true
					Input.parse_input_event(joy)
					joy = joy.duplicate() as InputEventJoypadButton
					joy.pressed = false
					Input.parse_input_event(joy)
			await get_tree().process_frame
			check(name + " paused joypad inventory never reaches underlying UI", input_probe.inventory_events == 0 and conductor.current.state == "paused")
			_send_key(KEY_ENTER)
			await get_tree().process_frame
			check(name + " mouse pause restores stage keyboard focus", get_viewport().gui_get_focus_owner() == stage_focus and conductor.current.state == "playing")
			input_probe.queue_free()
			var caption := conductor.current.get_node_or_null("TechnicalEdition") as Label
			check(name + " consumes visible edition resource", caption != null and caption.visible and caption.text == (definition.media[0] as NPSStageMedia).edition_caption)
			var owner: SaveFileManager = DataManager.get_file_data()
			check(name + " cursor uses stable event and stage identity", owner.nps_presentations.has(definition.event_id)
				and owner.nps_presentations[definition.event_id].get("stage_id") == definition.stage_ids[0])
			conductor.current.call("_advance")
			check(name + " actual continue persists stable cue", not str((owner.nps_presentations[definition.event_id].get("checkpoint", {}) as Dictionary).get("cue_id", "")).is_empty())
			var token_before := conductor.current.token
			conductor.abort_all()
			await get_tree().process_frame
			check(name + " abort restores world and keeps event pending", not get_tree().paused and not conductor.active
				and owner.nps_activations[definition.event_id].get("status") == "pending")
			conductor._ready_stage(token_before)
			check("late callback cannot resurrect disposed edition", not conductor.active and conductor.current == null)
	_reset_owner()
	var timeout_definition := NPSPerformanceDefinition.new()
	timeout_definition.event_id = "frm_event_departure_from_home"
	timeout_definition.edition_id = "timeout-fixture"
	timeout_definition.approved_scope_ref = "technical-negative-test"
	timeout_definition.stage_ids = ["loading"]
	timeout_definition.stages = [load("res://tests/nps/fixtures/not_ready_stage.tscn")]
	timeout_definition.prepare_timeout_seconds = 0.05
	var reasons: Array[String] = []
	conductor.presentation_failed.connect(func(_event: String, reason: String) -> void: reasons.append(reason))
	check("async prepare begins without false ready", conductor.begin_bound_catalog_presentation(timeout_definition)
		and conductor.current.state == "preparing")
	await get_tree().create_timer(0.14, true).timeout
	check("unready scene times out and releases world", reasons.has("prepare_timeout") and not conductor.active and not get_tree().paused)
	var file: SaveFileManager = DataManager.get_file_data()
	file.nps_presentations = {"existing": {"stage_id": "kept"}}
	var old_path := SaveFileManager.test_save_file_path
	SaveFileManager.test_save_file_path = "user://gv001-intentionally-missing-dir/blocked.tres"
	var write_error := file.write_presentation_checkpoint("existing", {"stage_id": "new"})
	check("write failure restores original in-memory cursor", write_error != OK and file.nps_presentations["existing"].get("stage_id") == "kept")
	check("cursor rejects nonserializable objects", file.write_presentation_checkpoint("unsafe", {"node": self}) == ERR_INVALID_DATA)
	SaveFileManager.test_save_file_path = old_path
	_reset_owner()
	file = DataManager.get_file_data()
	var definition := load("res://resources/performances/assessment-technical.tres") as NPSPerformanceDefinition
	file.nps_presentations[definition.event_id] = {
		"contract_version": 1, "edition_id": definition.edition_id,
		"stage_id": definition.stage_ids[0], "checkpoint": ["malformed"]
	}
	conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
	check("malformed cursor restarts safely", conductor.begin_bound_catalog_presentation(definition)
		and conductor.current.capture_presentation_checkpoint().get("cue_id") == "formula_assessment_zhang")
	conductor.abort_all()
	await get_tree().process_frame
	file.nps_presentations[definition.event_id] = {
		"contract_version": 1, "edition_id": "unavailable-old-edition",
		"stage_id": "deleted-stage", "checkpoint": {"cue_id": "future-cue"}
	}
	conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
	check("changed edition has a safe stable restart", conductor.begin_bound_catalog_presentation(definition)
		and conductor.current.capture_presentation_checkpoint().get("cue_id") == "formula_assessment_zhang")
	conductor.abort_all()
	await get_tree().process_frame
	file.nps_presentations[definition.event_id] = {
		"contract_version": {"wrong": 1}, "edition_id": definition.edition_id,
		"stage_id": definition.stage_ids[0], "checkpoint": {"cue_id": "formula_assessment_han"}
	}
	conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
	check("non-numeric contract safely restarts at first cue", conductor.begin_bound_catalog_presentation(definition)
		and conductor.current.capture_presentation_checkpoint().get("cue_id") == "formula_assessment_zhang")
	conductor.abort_all()
	await get_tree().process_frame
	var sound_definition := definition.duplicate(true) as NPSPerformanceDefinition
	var wrong_media := sound_definition.media[0] as NPSStageMedia
	wrong_media.texture_role = "full_scene"
	check("unknown media role rejected at runtime", wrong_media.validation_error() == "media_role_unknown")
	_reset_owner()
	file = DataManager.get_file_data()
	var ledger := NPSOutcomeLedger.new(file)
	var catalog := NPSApprovedEventCatalog.get_definition(definition.event_id)
	var created := ledger.begin_activation(definition.event_id, definition.event_id, catalog.skip_policy,
		catalog.allowed_effects, catalog.mandatory, catalog.business_plan)
	check("valid baseline activation created for damaged containers", created.get("ok", false))
	var valid_activation: Dictionary = file.nps_activations[definition.event_id].duplicate(true)
	for field in ["checkpoints", "outcome", "business_plan", "version"]:
		var malformed := valid_activation.duplicate(true)
		malformed[field] = "damaged"
		file.nps_activations[definition.event_id] = malformed
		check("malformed nested " + field + " refuses settlement", not ledger.resolve_activation(definition.event_id, "skip").get("ok", false))
		check("malformed nested " + field + " has no readable checkpoint", ledger.get_checkpoint_receipt(definition.event_id, "any").is_empty())
	file.nps_activations[definition.event_id] = valid_activation.duplicate(true)
	file.nps_activations[definition.event_id]["checkpoints"] = {"bad": "damaged"}
	check("malformed checkpoint child rejected", not ledger.resolve_activation(definition.event_id, "skip").get("ok", false))
	var campaign := FRMCampaignState.new()
	for bottle_state in ["none", "kicked"]:
		campaign.receive_data({"schema_version": 3, "opening_ch10_bottle_state": bottle_state,
			"opening_ch10_observations": {"inspect": true, "shake": true, "cap": true}})
		check("pre-pickup saved observations cleared for " + bottle_state, campaign.opening_ch10_observations.is_empty())
	campaign.receive_data({"schema_version": {}, "formula_sessions": {}})
	check("malformed numeric schema leaves campaign usable", campaign.opening_ch10_observations.is_empty())
	campaign.receive_data({"schema_version": 3, "formula_sessions": {}, "revision": []})
	check("malformed numeric counters use safe defaults", campaign.formula_sessions == 0 and campaign.revision == 0)
	campaign.free()
	_reset_owner()
	file = DataManager.get_file_data()
	file.player_data[1] = DataPlayer.new()
	ledger = NPSOutcomeLedger.new(file)
	var mist_catalog := NPSApprovedEventCatalog.get_definition(NPSApprovedEventCatalog.MIST_FERRY)
	var mist_id := "gv001-corrupt-mandatory"
	ledger.begin_activation(mist_id, NPSApprovedEventCatalog.MIST_FERRY, mist_catalog.skip_policy,
		mist_catalog.allowed_effects, mist_catalog.mandatory, mist_catalog.business_plan)
	ledger.commit_checkpoint(mist_id, "personal_reply", mist_id + ":personal_reply", "personal_response", "ask")
	var pending_mist: Dictionary = file.nps_activations[mist_id].duplicate(true)
	var before_xp: int = file.player_data[1].experience
	var pending_bytes := FileAccess.get_file_as_bytes(old_path)
	file.nps_activations[mist_id]["checkpoints"]["inspect_seal"] = {}
	check("empty mandatory receipt cannot settle rewards", not ledger.resolve_activation(mist_id, "complete").get("ok", false)
		and file.player_data[1].experience == before_xp and FileAccess.get_file_as_bytes(old_path) == pending_bytes)
	file.nps_activations[mist_id] = pending_mist.duplicate(true)
	file.nps_activations[mist_id]["checkpoints"]["inspect_seal"] = {
		"status": "applied", "checkpoint_id": "inspect_seal", "activation_id": "different-owner",
		"effect_id": "different-owner:inspect_seal", "effect_type": "inspect", "value": "seal"
	}
	check("receipt from another activation cannot settle rewards", not ledger.resolve_activation(mist_id, "skip").get("ok", false)
		and file.player_data[1].experience == before_xp and FileAccess.get_file_as_bytes(old_path) == pending_bytes)
	file.nps_activations[mist_id] = pending_mist.duplicate(true)
	check("actual mandatory interaction still commits once", ledger.commit_checkpoint(mist_id, "inspect_seal",
		mist_id + ":inspect_seal", "inspect", "seal").get("ok", false)
		and ledger.resolve_activation(mist_id, "complete").get("ok", false)
		and file.player_data[1].experience == before_xp + 25)
	_reset_owner()
	file = DataManager.get_file_data()
	file.nps_activations[definition.event_id] = "malformed-activation"
	file.write_save_file()
	var damaged_before := FileAccess.get_file_as_bytes(old_path)
	conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
	check("malformed Host activation is rejected without throw or pause", not conductor.begin_bound_catalog_presentation(definition)
		and not conductor.active and not get_tree().paused)
	check("malformed save bytes remain available for recovery", FileAccess.get_file_as_bytes(old_path) == damaged_before)
	var recovery_world := RecoveryWorld.new()
	add_child(recovery_world)
	var bridge: Node = (load("res://scripts/nps/frm_campaign_host_bridge.gd") as GDScript).new()
	add_child(bridge)
	bridge.world = recovery_world
	bridge.conductor = conductor
	bridge.call("_resume_pending_story_event")
	check("Continue recovery rejects malformed activation with visible message", recovery_world.messages.size() == 1
		and not conductor.active and not get_tree().paused)
	check("Continue recovery preserves damaged source for repair", FileAccess.get_file_as_bytes(old_path) == damaged_before)
	bridge.free()
	recovery_world.free()
	conductor.queue_free()
	await get_tree().process_frame
	SaveFileManager.test_save_file_path = ""
	print("PERFORMANCE_BINDING_RESULT passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 1)

func _check_binding_event_identity() -> void:
	_reset_owner()
	var owner: SaveFileManager = DataManager.get_file_data()
	owner.write_save_file()
	var before := FileAccess.get_file_as_bytes(SaveFileManager.test_save_file_path)
	var bridge := (load("res://scripts/nps/frm_campaign_host_bridge.gd") as GDScript).new() as Node
	var test_world := RecoveryWorld.new()
	bridge.world = test_world
	bridge.conductor = conductor
	var authored := load("res://resources/performances/departure-technical.tres") as NPSPerformanceDefinition
	var original_event := authored.event_id
	authored.event_id = "frm_event_formula_assessment"
	bridge.call("_start_story_event", original_event)
	check("wrong event binding fails before activation or legacy fallback", not conductor.active and owner.nps_activations.is_empty()
		and test_world.messages.size() == 1 and FileAccess.get_file_as_bytes(SaveFileManager.test_save_file_path) == before)
	authored.event_id = original_event
	bridge.free()
	test_world.free()

func _check_texture_input_contract() -> void:
	for path in ["res://resources/performances/paper.tres", "res://resources/performances/paper-alternative.tres"]:
		var media := (load(path) as NPSStageMedia).duplicate(true) as NPSStageMedia
		check("authored texture dimensions match imported input: " + path, media.expected_texture_size != Vector2i.ZERO and media.validation_error().is_empty())
		media.expected_texture_size.x += 1
		check("wrong replacement dimensions fail preflight: " + path, media.validation_error() == "media_dimensions_mismatch")
		media.expected_texture_size = Vector2i.ZERO
		check("legacy unspecified dimensions remain compatible: " + path, media.validation_error().is_empty())
		media.texture = null
		check("declared overlay requires its texture dependency: " + path, media.validation_error() == "media_texture_missing")

func _send_key(keycode: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = keycode
	key.pressed = true
	Input.parse_input_event(key)
	var released := InputEventKey.new()
	released.keycode = keycode
	released.pressed = false
	Input.parse_input_event(released)

func _check_replay_preserves_current_world() -> void:
	_reset_owner()
	var definition := (load("res://resources/performances/departure-technical.tres") as NPSPerformanceDefinition).duplicate(true) as NPSPerformanceDefinition
	definition.return_policy = "marker"
	definition.return_marker_id = "HistoricDeparture"
	var returns: Array[String] = []
	var outcomes: Array[String] = []
	var on_end := func(_event: String, outcome: String) -> void: outcomes.append(outcome)
	conductor.ended.connect(on_end)
	var on_return := func(marker: String) -> void: returns.append(marker)
	conductor.return_requested.connect(on_return)
	conductor.set_presentation_context({"map_id": "frm_map_rural_village"})
	var began := conductor.begin_bound_catalog_presentation(definition)
	check("marker event starts through real Host", began)
	if began:
		conductor.skip_all()
		await get_tree().process_frame
		check("live event still requests its authored landing marker", returns == ["HistoricDeparture"] and not conductor.active)
	var saved := FileAccess.get_file_as_bytes(SaveFileManager.test_save_file_path)
	returns.clear()
	for exit_mode in ["finish", "skip", "abort"]:
		outcomes.clear()
		conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
		var replayed := conductor.replay_bound_catalog_presentation(definition, definition.event_id)
		check("committed marker edition replays: " + exit_mode, replayed)
		if replayed:
			if exit_mode == "finish":
				conductor.current.finish_stage()
			elif exit_mode == "skip":
				conductor.skip_all()
			else:
				conductor.abort_all()
			await get_tree().process_frame
		check("replay keeps current world without historical relocation: " + exit_mode, returns.is_empty() and not conductor.active and not get_tree().paused)
		check("replay preserves persisted bytes: " + exit_mode, FileAccess.get_file_as_bytes(SaveFileManager.test_save_file_path) == saved)
		check("replay reports its actual terminal outcome: " + exit_mode, outcomes == ["aborted" if exit_mode == "abort" else "replayed"])
	conductor.return_requested.disconnect(on_return)
	conductor.ended.disconnect(on_end)

func _check_actual_world_bindings() -> void:
	var bridge: Node = (load("res://scripts/nps/frm_campaign_host_bridge.gd") as GDScript).new()
	var prior_trial := OS.get_environment("OPENING_ART_TRIAL")
	var prior_edition := OS.get_environment("GV001_EDITION")
	OS.set_environment("GV001_EDITION", "")
	for world_path in ["res://scenes/levels/frm_opening_home.tscn", "res://scenes/levels/frm_han_village.tscn"]:
		var actual_world := (load(world_path) as PackedScene).instantiate()
		bridge.world = actual_world
		var expected_scene := "res://scenes/nps/frm_opening_family.tscn" if world_path.contains("opening_home") \
			else "res://scenes/nps/frm_departure_from_home.tscn"
		for trial_value in ["", "1"]:
			OS.set_environment("OPENING_ART_TRIAL", trial_value)
			var approved: Array[PackedScene] = bridge.call("_event_scenes", "frm_event_departure_from_home")
			var definition := bridge.call("_performance_definition", "frm_event_departure_from_home", approved) as NPSPerformanceDefinition
			check("actual world keeps story routing independent of art toggle", definition != null
				and definition.stages[0].resource_path == expected_scene)
		actual_world.free()
	var family_scene: PackedScene = load("res://scenes/nps/frm_opening_family.tscn")
	var family_scenes: Array[PackedScene] = [family_scene]
	var authored := load("res://resources/performances/opening-family-technical.tres") as NPSPerformanceDefinition
	var original_stages := authored.stages.duplicate()
	# Exercise the content producer's real Resource edit point without changing
	# source files or Host policy. The bridge must preserve the authored scene.
	authored.stages = [load("res://scenes/nps/frm_departure_from_home.tscn")]
	var effective := bridge.call("_performance_definition", "frm_event_departure_from_home", family_scenes) as NPSPerformanceDefinition
	check("bridge honors an edited local binding scene instead of replacing it", effective != null
		and effective.stages[0] == authored.stages[0])
	authored.stages = original_stages
	bridge.free()
	OS.set_environment("OPENING_ART_TRIAL", prior_trial)
	OS.set_environment("GV001_EDITION", prior_edition)


func _check_native_package_entry() -> void:
	var entry = load("res://scripts/verification/gv001_package_entry.gd")
	check("ordinary startup args preserve the title entry", entry.resolve_request(PackedStringArray(["phase=writer"]), true) == {"requested": false})
	check("Release cannot enter package test cases", entry.resolve_request(PackedStringArray(["gv001_case=video-stage"]), false).get("error") == "debug_build_required")
	check("unknown case cannot select arbitrary content", entry.resolve_request(PackedStringArray(["gv001_case=res://scenes/levels/frm_han_village.tscn"]), true).get("error") == "case_not_allowed")
	check("duplicate package cases are rejected", entry.resolve_request(PackedStringArray(["gv001_case=video-stage", "gv001_case=opening-home"]), true).get("error") == "exactly_one_case_required")
	for case_id: String in entry.CASE_SCENES:
		var request: Dictionary = entry.resolve_request(PackedStringArray(["gv001_case=" + case_id]), true)
		check("package case resolves to its fixed existing runner: " + case_id, request.get("scene_path") == entry.CASE_SCENES[case_id] and ResourceLoader.exists(str(request.get("scene_path", ""))))


func _check_exported_profile_contract() -> void:
	# These approved profile fields were silently cleared by 4.7.2 text-to-binary
	# export with array-literal Packed defaults. This same runner executes in PCK.
	var uncle := load("res://content/characters/frm_han_third_uncle.tres") as FRMCharacterProfile
	check("exported uncle profile loads", uncle != null)
	if uncle != null:
		check("export preserves uncle source chapter metadata", uncle.source_chapters == PackedStringArray(["CH0001", "CH0002"]))
		check("export preserves uncle authored timepoints", uncle.timepoint_ids == PackedStringArray(["frm_t0_village", "frm_t1_admission"]))
		check("export preserves allowed uncle Explore topics", uncle.explore_topics == PackedStringArray(["family", "recommendation", "town", "unknown"]))
		var reaction := uncle.world_reaction_for(&"discovery", &"frm_map_rural_village", &"third_uncle", 1)
		check("exported profile retains guarded discovery reaction", not reaction.is_empty())
		check("exported discovery uses the existing family topic", StringName(reaction.get("topic_id", "")) == &"family")
	var doctor := load("res://content/characters/frm_mo_dafu.tres") as FRMCharacterProfile
	check("exported doctor profile loads", doctor != null)
	if doctor != null:
		check("export preserves source absence cutoffs", doctor.unavailable_chapters == PackedInt32Array([16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27]))
