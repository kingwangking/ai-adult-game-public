extends Node
## Targeted lifecycle and rendered-layout check, not physical GUI acceptance.
var failures := 0
var _prior_reduced_motion := false

func _ready() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ", label)
	if not ok:
		failures += 1

func _run() -> void:
	var prior_save_path := SaveFileManager.test_save_file_path
	var prior_debug_keys := Debugger.is_processing_unhandled_key_input()
	_prior_reduced_motion = Globals.user_prefs.reduced_motion if Globals.user_prefs != null else false
	if Globals.user_prefs != null:
		Globals.user_prefs.reduced_motion = false
	var stage = load("res://scenes/prototypes/opening_departure_preview.tscn").instantiate()
	add_child(stage)
	await get_tree().process_frame
	_check(stage.state == "playing", "NPS lifecycle starts")
	if OS.get_environment("OPENING_EXPECT_ART") == "1":
		_check(stage.initial_art != null and stage.farewell_art != null, "both SHA-checked trial plates loaded")
	_check(not Debugger.is_processing_unhandled_key_input(), "global save shortcuts disabled")
	_check(SaveFileManager.get_save_file_path() == "user://opening-departure-preview/save.tres", "save path isolated")
	stage.apply_accessibility_preferences(1.0, false)
	stage._pause_pressed()
	stage._advance()
	_check(stage.beat == 0 and stage.next.disabled, "pause holds presentation")
	stage._pause_pressed()
	stage._toggle_scene_view()
	_check(not stage.dialogue_panel.visible and stage.beat == 0, "view scene preserves beat")
	stage._toggle_scene_view()
	_check(stage.dialogue_panel.visible, "return to dialogue")
	var capture_dir := OS.get_environment("OPENING_PREVIEW_CAPTURE_DIR")
	if not capture_dir.is_empty():
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute(capture_dir)
		get_viewport().get_texture().get_image().save_png(capture_dir.path_join("b1-default-00.png"))
		stage._toggle_scene_view()
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(capture_dir.path_join("b1-scene.png"))
		stage._toggle_scene_view()
	var modes := [
		{"name": "default", "scale": 1.0, "contrast": false},
		{"name": "high-contrast", "scale": 1.4, "contrast": true},
	]
	for mode: Dictionary in modes:
		stage.apply_accessibility_preferences(float(mode["scale"]), bool(mode["contrast"]))
		if mode["name"] == "high-contrast":
			_check(stage.next.get_theme_font_size("font_size") == 20, "button text follows 140 percent scale")
			_check(stage.next.get_theme_color("font_color") == Color.WHITE, "high contrast button text")
	var first_art_rect := Rect2()
	for mode: Dictionary in modes:
		stage.apply_accessibility_preferences(float(mode["scale"]), bool(mode["contrast"]))
		var mode_caption_slot_rect := Rect2()
		var mode_panel_rect := Rect2()
		var mode_sidebar_rect := Rect2()
		for i in stage.BEATS.size():
			if i == 6:
				stage.view_scene.grab_focus()
			stage.beat = i
			stage._refresh()
			await _await_art_transition(stage)
			await get_tree().process_frame
			await get_tree().process_frame
			var viewport_rect: Rect2 = get_viewport().get_visible_rect()
			var art_rect: Rect2 = stage.room_art.get_global_rect() if stage.room_art != null else Rect2()
			var sidebar_rect: Rect2 = stage.dialogue_column.get_global_rect()
			var caption_rect: Rect2 = stage.caption.get_global_rect()
			var caption_slot_rect: Rect2 = stage.caption_slot.get_global_rect()
			var panel_rect: Rect2 = stage.dialogue_panel.get_global_rect()
			var next_rect: Rect2 = stage.next.get_global_rect()
			var heading_rect: Rect2 = stage.heading.get_global_rect()
			var view_rect: Rect2 = stage.view_scene.get_global_rect()
			if stage.room_art == null:
				_check(OS.get_environment("OPENING_EXPECT_ART") != "1",
					"required source plate loaded at %s beat %d" % [mode["name"], i])
			else:
				var expected_art_visible: bool = false
				if i != 6:
					expected_art_visible = stage.initial_art != null if i < 7 else stage.farewell_art != null
				_check(stage.room_art.visible == expected_art_visible
					and is_equal_approx(art_rect.position.x, viewport_rect.position.x)
					and is_equal_approx(art_rect.position.y, viewport_rect.position.y)
					and is_equal_approx(art_rect.size.x, viewport_rect.size.x)
					and is_equal_approx(art_rect.size.y, viewport_rect.size.y),
					"expected full-screen plate/neutral transition at %s beat %d" % [mode["name"], i])
				_check(is_equal_approx(stage.art_transition_overlay.modulate.a, 1.0 if i == 6 else 0.0),
					"time gap uses a settled neutral curtain at %s beat %d" % [mode["name"], i])
			_check(stage.view_scene.visible == (i != 6) and stage.view_scene.disabled == (i == 6),
				"scene inspection control is unavailable only while no scene is visible at %s beat %d" % [mode["name"], i])
			if i == 6:
				_check(get_viewport().gui_get_focus_owner() == stage.skip,
					"hidden scene inspection control moves focus to an available control")
			_check(sidebar_rect.position.x >= viewport_rect.size.x * 0.67
				and sidebar_rect.end.x <= viewport_rect.end.x * 0.98,
				"dialogue rail stays in the right empty margin at %s beat %d" % [mode["name"], i])
			_check(heading_rect.intersection(panel_rect).size == Vector2.ZERO,
				"heading does not overlap dialogue at %s beat %d" % [mode["name"], i])
			_check(view_rect.intersection(heading_rect).size == Vector2.ZERO
				and view_rect.position.x >= viewport_rect.position.x
				and view_rect.end.x <= viewport_rect.size.x * 0.33
				and view_rect.end.y <= viewport_rect.size.y * 0.30,
				"scene button remains in the clear upper-left at %s beat %d" % [mode["name"], i])
			_check(stage.caption.get_visible_line_count() >= stage.caption.get_line_count(),
				"caption fully wraps in the fixed slot at %s beat %d" % [mode["name"], i])
			_check(caption_rect.position.y >= caption_slot_rect.position.y
				and caption_rect.end.y <= caption_slot_rect.end.y,
				"caption remains inside the fixed subtitle area at %s beat %d" % [mode["name"], i])
			if i == 0:
				mode_caption_slot_rect = caption_slot_rect
				mode_panel_rect = panel_rect
				mode_sidebar_rect = sidebar_rect
				if mode["name"] == "default":
					first_art_rect = art_rect
			else:
				_check(is_equal_approx(art_rect.position.x, first_art_rect.position.x)
					and is_equal_approx(art_rect.position.y, first_art_rect.position.y)
					and is_equal_approx(art_rect.size.x, first_art_rect.size.x)
					and is_equal_approx(art_rect.size.y, first_art_rect.size.y),
					"art viewport stays fixed through %s beat %d" % [mode["name"], i])
				_check(is_equal_approx(caption_slot_rect.position.x, mode_caption_slot_rect.position.x)
					and is_equal_approx(caption_slot_rect.position.y, mode_caption_slot_rect.position.y)
					and is_equal_approx(caption_slot_rect.size.x, mode_caption_slot_rect.size.x)
					and is_equal_approx(caption_slot_rect.size.y, mode_caption_slot_rect.size.y),
					"subtitle reserve stays fixed through %s beat %d" % [mode["name"], i])
				_check(is_equal_approx(panel_rect.position.x, mode_panel_rect.position.x)
					and is_equal_approx(panel_rect.position.y, mode_panel_rect.position.y)
					and is_equal_approx(panel_rect.size.x, mode_panel_rect.size.x)
					and is_equal_approx(panel_rect.size.y, mode_panel_rect.size.y)
					and is_equal_approx(sidebar_rect.position.x, mode_sidebar_rect.position.x)
					and is_equal_approx(sidebar_rect.position.y, mode_sidebar_rect.position.y)
					and is_equal_approx(sidebar_rect.size.x, mode_sidebar_rect.size.x)
					and is_equal_approx(sidebar_rect.size.y, mode_sidebar_rect.size.y),
					"dialogue rail stays fixed through %s beat %d" % [mode["name"], i])
			_check(caption_rect.end.y <= next_rect.position.y, "caption avoids controls at %s beat %d" % [mode["name"], i])
			_check(next_rect.end.x <= panel_rect.end.x
				and next_rect.end.y <= panel_rect.end.y
				and next_rect.position.x >= panel_rect.position.x
				and next_rect.position.y >= panel_rect.position.y,
				"advance control stays inside dialogue panel at %s beat %d" % [mode["name"], i])
			_check(next_rect.position.y >= viewport_rect.position.y
				and next_rect.end.y <= viewport_rect.end.y,
				"advance control stays in viewport at %s beat %d" % [mode["name"], i])
			capture_dir = OS.get_environment("OPENING_PREVIEW_CAPTURE_DIR")
			if not capture_dir.is_empty() and i in [0, 3, 5, 6, 7, 10]:
				await RenderingServer.frame_post_draw
				DirAccess.make_dir_recursive_absolute(capture_dir)
				var capture_name := "b1-%s-%02d.png" % [mode["name"], i]
				_check(get_viewport().get_texture().get_image().save_png(capture_dir.path_join(capture_name)) == OK, "render captured " + capture_name)
	stage.beat = 0
	stage.state = "playing"
	stage._refresh()
	for _beat in stage.BEATS.size():
		stage._advance()
		await _await_art_transition(stage)
	_check(stage.state == "completed" and stage.next.disabled, "finish locks repeated advance")
	stage.queue_free()
	await get_tree().process_frame
	_check(SaveFileManager.test_save_file_path == prior_save_path and Debugger.is_processing_unhandled_key_input() == prior_debug_keys, "exit restores global debug settings")
	await _test_transition_interruptions()
	var skipped = load("res://scenes/prototypes/opening_departure_preview.tscn").instantiate()
	add_child(skipped)
	skipped._skip_exchange()
	_check(skipped.recap_pending and skipped.beat == 0, "skip preserves required recap before advancing")
	skipped._advance()
	_check(skipped.beat == 7 and skipped.state == "playing", "first skip advances to later visit, not departure")
	skipped._skip_exchange()
	_check(skipped.caption.text.contains("父母"), "farewell recap retains parental advice")
	skipped._advance()
	_check(skipped.state == "skipped" and skipped.next.disabled, "farewell skip finishes presentation once")
	skipped.queue_free()
	await get_tree().process_frame
	await _test_bound_opening_consumer()
	await _run_conductor_consumer(prior_save_path, prior_debug_keys)
	if Globals.user_prefs != null:
		Globals.user_prefs.reduced_motion = _prior_reduced_motion
	print("OPENING_PREVIEW_FAILURES=", failures)
	get_tree().quit(1 if failures else 0)

func _opening_family_definition(edition: String, art_trial: String = "1") -> NPSPerformanceDefinition:
	OS.set_environment("OPENING_ART_TRIAL", art_trial)
	OS.set_environment("GV001_EDITION", edition)
	var bridge_script: Script = load("res://scripts/nps/frm_campaign_host_bridge.gd")
	var bridge: Node = bridge_script.new() as Node if bridge_script != null else null
	if bridge == null:
		return null
	var home_scene := load("res://scenes/levels/frm_opening_home.tscn") as PackedScene
	if home_scene == null:
		bridge.free()
		return null
	var actual_home := home_scene.instantiate()
	bridge.set("world", actual_home)
	var selected_value: Variant = bridge.call("_event_scenes", "frm_event_departure_from_home")
	var selected_scenes: Array[PackedScene] = []
	if selected_value is Array:
		for candidate: Variant in selected_value:
			if candidate is PackedScene:
				selected_scenes.append(candidate)
	var definition := bridge.call("_performance_definition", "frm_event_departure_from_home", selected_scenes) as NPSPerformanceDefinition
	bridge.free()
	actual_home.free()
	return definition

func _test_bound_opening_consumer() -> void:
	const EVENT_ID := "frm_event_departure_from_home"
	var prior_trial := OS.get_environment("OPENING_ART_TRIAL")
	var prior_edition := OS.get_environment("GV001_EDITION")
	var technical := _opening_family_definition("technical", "0")
	var replacement := _opening_family_definition("replacement", "1")
	_check(technical != null and replacement != null
		and technical.event_id == EVENT_ID and replacement.event_id == EVENT_ID
		and technical.validation_error().is_empty()
		and replacement.validation_error().is_empty(),
		"actual FRM Bridge builds valid technical and replacement Opening Family definitions")
	if technical == null or replacement == null or technical.stages.is_empty() or replacement.stages.is_empty():
		OS.set_environment("OPENING_ART_TRIAL", prior_trial)
		OS.set_environment("GV001_EDITION", prior_edition)
		return
	var technical_media := technical.media[0] as NPSStageMedia if not technical.media.is_empty() else null
	var replacement_media := replacement.media[0] as NPSStageMedia if not replacement.media.is_empty() else null
	_check(technical.stages[0].resource_path == "res://scenes/nps/frm_opening_family.tscn"
		and replacement.stages[0].resource_path == technical.stages[0].resource_path
		and technical.stage_ids[0] == "opening_family"
		and replacement.stage_ids[0] == "opening_family",
		"Bridge selects the real family consumer with OPENING_ART_TRIAL set to 0 or 1")
	_check(technical_media != null and replacement_media != null
		and technical_media.texture_role == "paper_overlay"
		and replacement_media.texture_role == "paper_overlay"
		and technical_media.edition_caption == "技术预览 · 旧资产"
		and replacement_media.edition_caption == "替换验证 · 同一剧情"
		and technical_media.texture != null and replacement_media.texture != null
		and technical_media.texture.resource_path == "res://content/narrative/visuals/frm_cinematic_focus.svg"
		and replacement_media.texture.resource_path == "res://particles/smoke.png"
		and technical_media.texture != replacement_media.texture,
		"technical and replacement editions bind distinct real paper textures and labels")
	var stage := technical.stages[0].instantiate() as NPSStage
	_check(stage != null and not bool(stage.get("standalone_preview")),
		"actual family consumer is conductor-managed")
	if stage == null or technical_media == null or replacement_media == null:
		OS.set_environment("OPENING_ART_TRIAL", prior_trial)
		OS.set_environment("GV001_EDITION", prior_edition)
		return
	add_child(stage)
	await get_tree().process_frame
	stage.call("apply_accessibility_preferences", 1.0, false)
	var cue_ids: Array[String] = []
	var checkpoints: Array[Dictionary] = []
	var host_interactions: Array[String] = []
	var expected_semantic_cues: Array[String] = [
		"b1_return", "b1_uncle_offer", "b1_father_hesitation", "b1_terms", "b1_hanli_thought",
		"b1_consent", "b1_same_day_departure", "b1_month_later", "b1_father_advice",
		"b1_mother_advice", "b1_return_promise"
	]
	var actual_semantic_cues: Array[String] = []
	for index in expected_semantic_cues.size():
		actual_semantic_cues.append(str(stage.call("_cue_id_for_beat", index)))
	var unique_cues: Dictionary = {}
	for cue_id in actual_semantic_cues:
		unique_cues[cue_id] = true
	_check(actual_semantic_cues == expected_semantic_cues
		and unique_cues.size() == actual_semantic_cues.size(),
		"all eleven source rows carry unique, stable semantic cue IDs")
	stage.cue_reached.connect(func(cue_id: String, _token: String) -> void: cue_ids.append(cue_id))
	stage.presentation_checkpoint.connect(func(snapshot: Dictionary, _token: String) -> void:
		checkpoints.append(snapshot.duplicate(true)))
	stage.interaction_requested.connect(func(checkpoint_id: String, _value: String, _token: String) -> void:
		host_interactions.append(checkpoint_id))
	stage.prepare({"event_id": EVENT_ID, "token": "opening-family-media-test"}, technical_media, {})
	stage.play_stage()
	_check(stage.state == "playing"
		and stage.get("_stage_media") == technical_media
		and stage.get("_paper_overlay_texture") == technical_media.texture
		and (stage.get("_edition_caption") as Label).text == technical_media.edition_caption,
		"family consumer applies the actual NPSStageMedia texture, accent and edition label")
	_check((stage.get("_paper_overlay") as TextureRect).get_parent() == stage.get("dialogue_panel")
		and (stage.get("_paper_overlay") as TextureRect).visible,
		"paper texture stays inside the dialogue panel behind its text and away from character art")
	_check(not cue_ids.is_empty() and cue_ids[0] == "b1_return"
		and not checkpoints.is_empty() and checkpoints[0].get("version") == 1
		and checkpoints[0].get("event_id") == EVENT_ID
		and checkpoints[0].get("cue_id") == "b1_return",
		"play emits a versioned event-bound semantic cue checkpoint")
	stage.call("_advance")
	stage.call("_advance")
	var stable_snapshot: Dictionary = stage.call("capture_presentation_checkpoint")
	_check(stable_snapshot.get("cue_id") == "b1_father_hesitation"
		and cue_ids.back() == "b1_father_hesitation"
		and checkpoints.back().get("cue_id") == "b1_father_hesitation"
		and stable_snapshot.get("recap_pending") == false,
		"progress checkpoint uses stable authored cue ID and normal recap state")
	stage.set("beat", 9)
	stage.call("restore_presentation_checkpoint", stable_snapshot)
	_check(int(stage.get("beat")) == 2 and not bool(stage.get("recap_pending")),
		"typed checkpoint restore returns to the same stable beat")
	stage.call("restore_presentation_checkpoint", {
		"version": 1, "event_id": EVENT_ID, "cue_id": "future_or_unknown_cue", "recap_pending": false
	})
	_check(int(stage.get("beat")) == 0 and not bool(stage.get("recap_pending")),
		"unknown checkpoint cue safely restarts the presentation at its first beat")
	stage.call("restore_presentation_checkpoint", {
		"version": 1, "event_id": EVENT_ID, "cue_id": "b1_beat_04", "recap_pending": false
	})
	_check(int(stage.get("beat")) == 0 and not bool(stage.get("recap_pending")),
		"legacy ordinal cue IDs safely restart at the first beat")
	stage.call("restore_presentation_checkpoint", {
		"version": 1, "event_id": EVENT_ID, "cue_id": "b1_beat_04", "recap_pending": "not-a-bool"
	})
	_check(int(stage.get("beat")) == 0 and not bool(stage.get("recap_pending")),
		"malformed checkpoint fields are guarded and cannot advance presentation state")
	stage.set("beat", 1)
	stage.call("_skip_exchange")
	var recap_snapshot: Dictionary = stage.call("capture_presentation_checkpoint")
	stage.set("beat", 3)
	stage.set("recap_pending", false)
	stage.call("restore_presentation_checkpoint", recap_snapshot)
	_check(int(stage.get("beat")) == 1 and bool(stage.get("recap_pending"))
		and (stage.get("speaker") as Label).text == "本段摘要",
		"checkpoint restore reconstructs the mandatory recap substate")
	stage.call("apply_accessibility_preferences", 1.0, true)
	_check(not (stage.get("_paper_overlay") as TextureRect).visible
		and (stage.get("dialogue_panel") as PanelContainer).get_theme_stylebox("panel").bg_color == Color.BLACK,
		"high contrast hides paper texture and keeps an opaque black dialogue panel")
	stage.call("apply_accessibility_preferences", 1.0, false)
	stage.set("beat", 5)
	stage.set("recap_pending", false)
	stage.call("apply_presentation_preferences", false)
	if Globals.user_prefs != null:
		Globals.user_prefs.reduced_motion = true
	stage.call("_refresh")
	stage.call("_advance")
	stage.call("apply_presentation_preferences", Globals.user_prefs.reduced_motion if Globals.user_prefs != null else true)
	var room_art: TextureRect = stage.get("room_art") as TextureRect
	if room_art != null and room_art.texture != null:
		_check(int(stage.get("beat")) == 6 and not room_art.visible
			and room_art.texture == stage.get("initial_art")
			and is_equal_approx((stage.get("art_transition_overlay") as ColorRect).modulate.a, 1.0),
			"low motion cancels same-day fade on the neutral curtain without exposing the later plate")
	else:
		_check(not bool(stage.get("art_transition_active")) and stage.get("art_transition_tween") == null,
			"low motion cancels transition state when trial art is unavailable")
	stage.call("_advance")
	if room_art != null and room_art.texture != null:
		_check(int(stage.get("beat")) == 7 and room_art.texture == stage.get("farewell_art")
			and room_art.visible and is_equal_approx((stage.get("art_transition_overlay") as ColorRect).modulate.a, 0.0)
			and not bool(stage.get("art_transition_active")),
			"low motion reveals the month-later plate only after entering its authored beat")
	else:
		_check(not bool(stage.get("art_transition_active")) and stage.get("art_transition_tween") == null,
			"low motion keeps the no-art route free of transition tweens")
	stage.set("beat", 5)
	stage.set("recap_pending", false)
	stage.call("_refresh")
	stage.call("_advance")
	_check(int(stage.get("beat")) == 6 and not bool(stage.get("art_transition_active"))
		and stage.get("art_transition_tween") == null,
		"starting the same-day beat with reduced motion enabled creates no transition Tween")
	stage.call("_advance")
	if room_art != null and room_art.texture != null:
		_check(int(stage.get("beat")) == 7 and room_art.texture == stage.get("farewell_art")
			and room_art.visible and not bool(stage.get("art_transition_active")),
			"reduced-motion entry reveals the later plate only after its authored beat")
	else:
		_check(not bool(stage.get("art_transition_active")) and stage.get("art_transition_tween") == null,
			"reduced-motion month-later entry creates no transition Tween")
	_check(host_interactions.is_empty(), "local presentation replay and checkpoint restore emit no Host Canon actions")
	stage.queue_free()
	await get_tree().process_frame
	if Globals.user_prefs != null:
		Globals.user_prefs.reduced_motion = false
	OS.set_environment("OPENING_ART_TRIAL", prior_trial)
	OS.set_environment("GV001_EDITION", prior_edition)

func _run_conductor_consumer(prior_save_path: String, prior_debug_keys: bool) -> void:
	const EVENT_ID := "frm_event_departure_from_home"
	const ACTIVATION_ID := "opening-family-preview-runner"
	const SAVE_PATH := "user://opening-departure-host-runner/save.tres"
	var absolute_save_path := ProjectSettings.globalize_path(SAVE_PATH)
	DirAccess.make_dir_recursive_absolute(absolute_save_path.get_base_dir())
	if FileAccess.file_exists(SAVE_PATH):
		_check(DirAccess.remove_absolute(absolute_save_path) == OK, "remove only this runner's isolated Save slot")
	SaveFileManager.test_save_file_path = SAVE_PATH
	DataManager.reset_file_data()
	var owner: SaveFileManager = DataManager.get_file_data()
	var scene := load("res://scenes/nps/frm_opening_family.tscn") as PackedScene
	var conductor_scene := load("res://scenes/nps/conductor.tscn") as PackedScene
	var probe := scene.instantiate() as NPSStage if scene != null else null
	_check(scene != null and probe != null and not bool(probe.get("standalone_preview")),
		"new Opening Family consumer scene selects conductor-managed mode")
	_check(conductor_scene != null and owner != null, "existing NPSConductor and Save owner load")
	if probe != null:
		probe.free()
	if scene == null or conductor_scene == null or owner == null:
		_cleanup_host_runner(SAVE_PATH, prior_save_path, prior_debug_keys)
		return
	var conductor := conductor_scene.instantiate() as NPSConductor
	add_child(conductor)
	var ended: Array[Dictionary] = []
	conductor.ended.connect(func(event_id: String, outcome: String) -> void:
		ended.append({"event_id": event_id, "outcome": outcome})
	)
	var debug_keys_before := Debugger.is_processing_unhandled_key_input()
	var override_before := SaveFileManager.test_save_file_path
	var wrong_started := conductor.start_presentation("unapproved_wrong_event", [scene])
	await get_tree().process_frame
	_check(wrong_started and not conductor.active and conductor.current == null
		and not ended.is_empty()
		and ended.back().get("event_id", "") == "unapproved_wrong_event"
		and ended.back().get("outcome", "") == "failed",
		"managed Stage rejects an event other than frm_event_departure_from_home")
	_check(not FileAccess.file_exists(SAVE_PATH) and owner.nps_activations.is_empty()
		and SaveFileManager.test_save_file_path == override_before
		and Debugger.is_processing_unhandled_key_input() == debug_keys_before,
		"rejected event writes no Host receipt and leaves Save/debug settings untouched")

	var started := conductor.start_presentation(EVENT_ID, [scene])
	await get_tree().process_frame
	var managed_stage: Variant = conductor.current
	_check(started and managed_stage != null and managed_stage.state == "playing"
		and str(managed_stage.get("presentation_event_id")) == EVENT_ID
		and managed_stage.token == conductor.current.token and not managed_stage.token.is_empty(),
		"normal conductor prepare passes approved event and its live token before play")
	if managed_stage == null:
		conductor.queue_free()
		_cleanup_host_runner(SAVE_PATH, prior_save_path, prior_debug_keys)
		return
	var cues: Array[Dictionary] = []
	managed_stage.cue_reached.connect(func(cue_id: String, token: String) -> void:
		cues.append({"cue_id": cue_id, "token": token})
	)
	managed_stage.call("_advance")
	_check(not cues.is_empty() and cues.back().get("cue_id", "") == "b1_uncle_offer"
		and cues.back().get("token", "") == conductor.current.token,
		"authored checkpoint signal carries the conductor's current anti-stale token")
	managed_stage.call("_pause_pressed")
	_check(managed_stage.state == "paused", "managed presentation can pause before skip")
	conductor.skip_all()
	_check(managed_stage.state == "playing" and bool(managed_stage.get("recap_pending"))
		and (managed_stage.get("speaker") as Label).text == "本段摘要",
		"Conductor skip resumes paused Stage into the required first recap")
	managed_stage.call("_advance")
	_check(int(managed_stage.get("beat")) == 7 and not bool(managed_stage.get("recap_pending")),
		"first recap continues to the later farewell beat group")
	conductor.skip_all()
	_check(bool(managed_stage.get("recap_pending"))
		and (managed_stage.get("speaker") as Label).text == "本段摘要",
		"second Conductor skip exposes the farewell recap instead of ending early")
	managed_stage.call("_advance")
	for _frame in 4:
		await get_tree().process_frame
	_check(not conductor.active and conductor.current == null and ended.back().get("outcome", "") == "skipped",
		"managed Stage ends only after the player confirms both recap groups")
	_check(not FileAccess.file_exists(SAVE_PATH) and owner.game_data == null
		and owner.nps_activations.is_empty(),
		"display-only managed ending has no self-authored Canon, Save or reward mutation")
	_check(SaveFileManager.test_save_file_path == override_before
		and Debugger.is_processing_unhandled_key_input() == debug_keys_before,
		"managed Stage never changes the active Save override or global debugger hotkey")

	# Seed a real author-approved completed receipt in this test-only slot, then
	# verify conductor replay can consume the stage repeatedly without re-writing it.
	owner.game_data = DataGame.new()
	var definition := NPSApprovedEventCatalog.get_definition(EVENT_ID)
	var ledger := NPSOutcomeLedger.new(owner)
	var activation := ledger.begin_activation(ACTIVATION_ID, EVENT_ID,
		str(definition.get("skip_policy", "")), definition.get("allowed_effects", {}),
		definition.get("mandatory", []), definition.get("business_plan", {}))
	_check(activation.get("ok", false), "fixture creates the exact approved Host event contract")
	var committed := ledger.resolve_activation(ACTIVATION_ID, "complete") if activation.get("ok", false) else {}
	_check(committed.get("ok", false), "fixture commits the existing approved story-only outcome")
	if not committed.get("ok", false):
		conductor.queue_free()
		_cleanup_host_runner(SAVE_PATH, prior_save_path, prior_debug_keys)
		return
	var prior_trial := OS.get_environment("OPENING_ART_TRIAL")
	var prior_edition := OS.get_environment("GV001_EDITION")
	var technical_definition := _opening_family_definition("technical")
	var replacement_definition := _opening_family_definition("replacement")
	var replay_definitions_ready := technical_definition != null and replacement_definition != null \
		and not technical_definition.stages.is_empty() and not replacement_definition.stages.is_empty() \
		and not technical_definition.media.is_empty() and not replacement_definition.media.is_empty() \
		and technical_definition.media[0] is NPSStageMedia and replacement_definition.media[0] is NPSStageMedia
	_check(replay_definitions_ready
		and technical_definition.stages[0].resource_path == "res://scenes/nps/frm_opening_family.tscn"
		and replacement_definition.stages[0].resource_path == technical_definition.stages[0].resource_path,
		"read-only replay definitions come from the actual Bridge-selected family consumer")
	if not replay_definitions_ready:
		OS.set_environment("OPENING_ART_TRIAL", prior_trial)
		OS.set_environment("GV001_EDITION", prior_edition)
		conductor.queue_free()
		_cleanup_host_runner(SAVE_PATH, prior_save_path, prior_debug_keys)
		return
	# Keep the same private trial route active while actual family scenes are
	# instantiated; only the NPSStageMedia edition changes between replays.
	OS.set_environment("OPENING_ART_TRIAL", "1")
	var technical_replay_media := technical_definition.media[0] as NPSStageMedia \
		if technical_definition != null and not technical_definition.media.is_empty() else null
	var replacement_replay_media := replacement_definition.media[0] as NPSStageMedia \
		if replacement_definition != null and not replacement_definition.media.is_empty() else null
	var bytes_before := FileAccess.get_file_as_bytes(SAVE_PATH)
	var host_before := owner.nps_activations.duplicate(true)
	var quest_before := owner.game_data.quest_state.duplicate(true)
	var replay_started := conductor.replay_bound_catalog_presentation(technical_definition, ACTIVATION_ID) \
		if technical_definition != null else false
	var replay_stage: Variant = conductor.current
	var first_replay_token := str(replay_stage.get("token")) if replay_stage != null else ""
	_check(replay_started and replay_stage != null and str(replay_stage.get("presentation_event_id")) == EVENT_ID
		and replay_stage.token == conductor.current.token
		and replay_stage.get("_stage_media") == technical_replay_media,
		"read-only technical replay is prepared by NPSConductor with its bound media")
	if replay_stage != null:
		_check((replay_stage.get("_edition_caption") as Label).text == "技术预览 · 旧资产"
			and replay_stage.get("_paper_overlay_texture") == technical_replay_media.texture,
			"technical Host replay renders the technical caption and source texture")
	if replay_started and replay_stage != null:
		for _beat in 11:
			replay_stage.call("_advance")
			await _await_art_transition(replay_stage)
			await get_tree().process_frame
	for _frame in 5:
		await get_tree().process_frame
	_check(not conductor.active and conductor.current == null
		and ended.back().get("outcome", "") == "replayed",
		"completed managed replay cleans its Stage and conductor lifecycle")
	_check(FileAccess.get_file_as_bytes(SAVE_PATH) == bytes_before
		and owner.nps_activations == host_before and owner.game_data.quest_state == quest_before
		and ledger.committed_event_count(ACTIVATION_ID) == 1,
		"NPSStage replay ending leaves committed Host bytes, quest and receipt unchanged")
	var second_replay := conductor.replay_bound_catalog_presentation(replacement_definition, ACTIVATION_ID) \
		if replacement_definition != null else false
	var second_stage: Variant = conductor.current
	_check(second_replay and second_stage != null and second_stage != replay_stage
		and second_stage.token != first_replay_token
		and second_stage.get("_stage_media") == replacement_replay_media,
		"replacement edition replays through a fresh family Stage and distinct media binding")
	if second_stage != null:
		_check((second_stage.get("_edition_caption") as Label).text == "替换验证 · 同一剧情"
			and second_stage.get("_paper_overlay_texture") == replacement_replay_media.texture
			and replacement_replay_media.texture != technical_replay_media.texture,
			"replacement Host replay renders its alternate label and alternate texture")
	if second_replay and second_stage != null:
		for _beat in 11:
			second_stage.call("_advance")
			await _await_art_transition(second_stage)
			await get_tree().process_frame
	for _frame in 5:
		await get_tree().process_frame
	_check(not conductor.active and conductor.current == null
		and FileAccess.get_file_as_bytes(SAVE_PATH) == bytes_before
		and owner.nps_activations == host_before and owner.game_data.quest_state == quest_before,
		"second replay also cleans up without another Host/Canon write")
	_check(SaveFileManager.test_save_file_path == override_before
		and Debugger.is_processing_unhandled_key_input() == debug_keys_before,
		"managed replay cleanup preserves caller Save/debug settings")
	conductor.queue_free()
	await get_tree().process_frame
	OS.set_environment("OPENING_ART_TRIAL", prior_trial)
	OS.set_environment("GV001_EDITION", prior_edition)
	_cleanup_host_runner(SAVE_PATH, prior_save_path, prior_debug_keys)
	_check(SaveFileManager.test_save_file_path == prior_save_path
		and Debugger.is_processing_unhandled_key_input() == prior_debug_keys,
		"test restores the exact caller Save and debugger state")
	_check(not FileAccess.file_exists(SAVE_PATH), "runner leaves no isolated Save fixture behind")

func _cleanup_host_runner(save_path: String, prior_save_path: String, prior_debug_keys: bool) -> void:
	var absolute_save_path := ProjectSettings.globalize_path(save_path)
	if FileAccess.file_exists(save_path):
		_check(DirAccess.remove_absolute(absolute_save_path) == OK,
			"remove only this runner's isolated Save fixture")
	SaveFileManager.test_save_file_path = prior_save_path
	Debugger.set_process_unhandled_key_input(prior_debug_keys)

func _await_art_transition(stage: Variant) -> void:
	if stage == null or not bool(stage.get("art_transition_active")):
		return
	var transition: Tween = stage.get("art_transition_tween")
	if transition != null and transition.is_valid():
		await transition.finished
	await get_tree().process_frame

func _test_transition_interruptions() -> void:
	var stage = load("res://scenes/prototypes/opening_departure_preview.tscn").instantiate()
	add_child(stage)
	await get_tree().process_frame
	if stage.room_art == null:
		_check(OS.get_environment("OPENING_EXPECT_ART") != "1",
			"transition interaction checks have the source plates when art is required")
		stage.queue_free()
		await get_tree().process_frame
		return
	stage.beat = 5
	stage._refresh()
	stage._advance()
	_check(stage.beat == 6 and stage.art_transition_active and stage.next.disabled,
		"same-day departure begins a non-advanceable fade to neutral")
	stage._advance()
	_check(stage.beat == 6 and stage.art_transition_active,
		"rapid advance input cannot skip or flash through the transition")
	stage._pause_pressed()
	var paused_alpha: float = stage.art_transition_overlay.modulate.a
	await get_tree().process_frame
	await get_tree().process_frame
	_check(stage.state == "paused" and not stage.art_transition_tween.is_running()
		and is_equal_approx(stage.art_transition_overlay.modulate.a, paused_alpha),
		"pause holds the transition at its current curtain opacity")
	stage._pause_pressed()
	await _await_art_transition(stage)
	_check(stage.state == "playing" and not stage.art_transition_active
		and is_equal_approx(stage.art_transition_overlay.modulate.a, 1.0),
		"resume completes the same transition without revealing the old scene")
	stage.beat = 5
	stage._refresh()
	stage._advance()
	stage._skip_exchange()
	_check(stage.recap_pending and not stage.art_transition_active
		and is_equal_approx(stage.art_transition_overlay.modulate.a, 1.0)
		and not stage.room_art.visible and not stage.next.disabled,
		"skip during same-day fade settles on neutral and keeps recap advance available")
	stage._advance()
	_check(stage.beat == 7 and stage.art_transition_active
		and stage.room_art.texture == stage.farewell_art
		and is_equal_approx(stage.art_transition_overlay.modulate.a, 1.0),
		"month-later plate is installed only behind the opaque time curtain")
	stage._advance()
	_check(stage.beat == 7 and stage.art_transition_active,
		"rapid advance cannot expose a partially faded month-later scene")
	stage._skip_exchange()
	_check(stage.recap_pending and not stage.art_transition_active
		and stage.room_art.visible and is_equal_approx(stage.art_transition_overlay.modulate.a, 0.0)
		and not stage.next.disabled,
		"skip during farewell fade settles the correct later plate and recap controls")
	stage.abort_stage()
	_check(stage.state == "aborted" and not stage.art_transition_active,
		"cancel/abort stops art transitions without stale completion callbacks")
	stage.queue_free()
	await get_tree().process_frame
