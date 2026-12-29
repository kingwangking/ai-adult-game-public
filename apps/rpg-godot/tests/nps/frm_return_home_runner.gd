extends Node
## Isolated regression for the CH0096–CH0099 return-home Stage candidate.
## It validates cue signaling and NPS lifecycle only; no Host is instantiated.

const StageScene := preload("res://scenes/nps/frm_return_home.tscn")
const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
const EVENT_ID := "frm_event_frm_return_home"
const MAP_ID := "frm_map_rural_village"
const CUE_PATH := "res://content/narrative/frm_return_home_cues.json"

var _passed := 0
var _failures: Array[String] = []

func _ready() -> void:
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_RETURN_HOME_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_RETURN_HOME_FAIL " + label)

func _new_stage(event_id: String = EVENT_ID, map_id: String = MAP_ID, token_value: String = "return-home:test") -> NPSStage:
	var stage := StageScene.instantiate() as NPSStage
	add_child(stage)
	await get_tree().process_frame
	stage.prepare({"event_id": event_id, "map_id": map_id, "token": token_value}, null, {})
	await get_tree().process_frame
	return stage

func _run() -> void:
	var capture_requested := OS.get_cmdline_user_args().has("--capture-return-home-reunion")
	var layout_only := OS.get_cmdline_user_args().has("--return-home-layout-only")
	var cue_file := FileAccess.open(CUE_PATH, FileAccess.READ)
	_check("dedicated cue file exists", cue_file != null)
	if cue_file == null:
		get_tree().quit(3)
		return
	var cue_data: Variant = JSON.parse_string(cue_file.get_as_text())
	cue_file.close()
	_check("cue document parses as an object", cue_data is Dictionary)
	if not cue_data is Dictionary:
		get_tree().quit(3)
		return
	var contract: Dictionary = cue_data.get("contract", {})
	var beats: Array = cue_data.get("beats", [])
	_check("candidate event, village route, Host flag, and skip policy are explicit metadata only",
		contract.get("event_id") == EVENT_ID
		and contract.get("map_id") == MAP_ID
		and contract.get("host_story_flag_target") == "frm.story.frm_return_home.completed"
		and contract.get("skip_policy") == "skip_and_resolve"
		and contract.get("candidate_status") == "registered_in_host_catalog_no_rewards")
	_check("all source chapters are keyed without embedding original prose",
		contract.get("source_chapter_ids") == ["CH0096", "CH0097", "CH0098", "CH0099"]
		and contract.get("asset_rights") == "local_internal_unlicensed"
		and contract.get("external_media", []).is_empty()
		and beats.size() == 7)
	_check("later years are a summary card rather than realtime play",
		beats[3].get("time_mode") == "summary_only_not_real_time_play"
		and str(beats[3].get("perspective", "")).contains("does not know"))
	_check("journey is compressed into a five-day time card",
		beats[4].get("time_mode") == "summary_only_five_day_travel"
		and str(beats[4].get("body", "")).contains("五日"))
	_check("wedding remains distant, nonsexual, and makes no consent claim",
		str(contract.get("age_and_consent_guard", "")).contains("nonsexual")
		and str(beats[5].get("body", "")).contains("十六七岁")
		and str(beats[5].get("body", "")).contains("没有说明")
		and str(beats[5].get("detail", "")).contains("不增添"))
	var expected_visuals := [
		"talisman_limits", "gate_departure", "medicine_letter", "later_years_timecard",
		"five_day_carriage", "distant_family_wedding", "walk_away"
	]
	var visuals_resolve := beats.size() == expected_visuals.size()
	for index in range(mini(beats.size(), expected_visuals.size())):
		visuals_resolve = visuals_resolve and str(beats[index].get("visual", "")) == expected_visuals[index]
	_check("cue visuals map to procedural drawings and no raw novel text is included",
		visuals_resolve and str(beats[5].get("body", "")).find("原文：") == -1)
	if layout_only:
		await _test_rh05_private_trial()
	else:
		await _test_private_hd_trial_fallbacks()

	var wrong_event := StageScene.instantiate() as NPSStage
	add_child(wrong_event)
	await get_tree().process_frame
	var event_failures: Array[String] = []
	wrong_event.stage_failed.connect(func(reason: String, _token: String) -> void: event_failures.append(reason))
	wrong_event.prepare({"event_id": "wrong", "map_id": MAP_ID, "token": "return-home:wrong-event"}, null, {})
	_check("wrong event is rejected before ready", event_failures == ["frm_event_mismatch"] and wrong_event.state == "detached")
	wrong_event.queue_free()
	await get_tree().process_frame

	var wrong_map := StageScene.instantiate() as NPSStage
	add_child(wrong_map)
	await get_tree().process_frame
	var map_failures: Array[String] = []
	wrong_map.stage_failed.connect(func(reason: String, _token: String) -> void: map_failures.append(reason))
	wrong_map.prepare({"event_id": EVENT_ID, "map_id": "u3_frm_map_caixia_gate_cliff", "token": "return-home:wrong-map"}, null, {})
	_check("old cliff location is rejected; village is the selected trigger route",
		map_failures == ["frm_map_mismatch"] and wrong_map.state == "detached")
	wrong_map.queue_free()
	await get_tree().process_frame

	var stage := StageScene.instantiate() as NPSStage
	add_child(stage)
	await get_tree().process_frame
	var supplied_context := {"event_id": EVENT_ID, "map_id": MAP_ID, "token": "return-home:test"}
	var original_context := supplied_context.duplicate(true)
	stage.prepare(supplied_context, null, {})
	await get_tree().process_frame
	var cue_ids: Array[String] = []
	var interactions: Array[String] = []
	var outcomes: Array[String] = []
	stage.cue_reached.connect(func(cue_id: String, _token: String) -> void: cue_ids.append(cue_id))
	stage.interaction_requested.connect(func(checkpoint_id: String, _value: String, _token: String) -> void: interactions.append(checkpoint_id))
	stage.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
	var context_copy := {"event_id": EVENT_ID, "map_id": MAP_ID, "token": "return-home:test"}
	_check("valid source event prepares with explicit candidate contract", stage.state == "ready"
		and stage.get_script().get_script_constant_map().get("EVENT_ID") == EVENT_ID
		and stage.get_script().get_script_constant_map().get("MAP_ID") == MAP_ID
		and stage.get_script().get_script_constant_map().get("HOST_STORY_FLAG_TARGET") == "frm.story.frm_return_home.completed"
		and stage.get_script().get_script_constant_map().get("SKIP_POLICY") == "skip_and_resolve")
	_check("stage uses only locally generated sound and authored vector art",
		stage.get_node("ProceduralAmbience").stream is AudioStreamWAV
		and stage.get_node_or_null("Host") == null
		and stage.get_node_or_null("Save") == null
		and stage.get_node_or_null("CampaignState") == null)
	_check("no media paths or state writers are supplied by the cue file",
		contract.get("external_media", []).is_empty()
		and str(stage.get_script().source_code).find("DataManager") == -1
		and str(stage.get_script().source_code).find("SaveFileManager") == -1)

	stage.play_stage()
	_check("play emits only the opening presentation cue", stage.state == "playing"
		and cue_ids == [str(beats[0].get("cue_id", ""))] and interactions.is_empty())
	_check("player-facing time note and status use story context without production metadata",
		stage.get_node("SourceNote").text == "时间：往事回顾"
		and stage.get_node("Status").text.begins_with("1/7 ")
		and not stage.get_node("Header").text.contains("CH0096")
		and not stage.get_node("Status").text.contains("Host")
		and not stage.get_node("Status").text.contains("cue"))
	_check("CH0096 values are framed as one talisman's observations",
		_story_label(stage).text.contains("一刻钟")
		and _story_label(stage).text.contains("二十丈")
		and _story_label(stage).text.contains("三十丈")
		and _story_label(stage).text.contains("这一枚符箓"))

	var ink_ui := load("res://scripts/ui/frm_ui_ink_trial.gd")
	var ink_enabled: bool = ink_ui.enabled()
	stage.apply_accessibility_preferences(1.0, false)
	await get_tree().process_frame
	_check("100% illustration annotations retain their full words inside the picture",
		_illustration_captions_fit(stage, 1.0, false))
	stage.apply_accessibility_preferences(1.4, false)
	await get_tree().process_frame
	_check("paper mode keeps the heading readable on the dark stage outside the paper",
		not ink_enabled or stage.get_node("Header").get_theme_color("font_color") == Color("f4ead4"))
	_check("140% return-home copy and detail fit their regions without clipping or overlap",
		_reading_layout_fits(stage))
	_check("140% illustration annotations scale and remain inside the picture",
		_illustration_captions_fit(stage, 1.4, false))
	var advance_button := stage.get_node("Advance") as Button
	_check("paper mode styles the existing action buttons only when its complete kit is enabled",
		(advance_button.has_theme_stylebox_override("normal") and advance_button.get_theme_color("font_color") == ink_ui.INK)
		if ink_enabled else not advance_button.has_theme_stylebox_override("normal"))
	stage.apply_accessibility_preferences(1.4, true)
	await get_tree().process_frame
	var accessible_labels: Array[Label] = [
		stage.get_node("Header"), stage.get_node("Title"), _story_label(stage),
		stage.get_node("SourceNote"), stage.get_node("Status"), stage.get_node("Detail")
	]
	var high_contrast_captions := true
	if ink_enabled:
		for caption in accessible_labels:
			high_contrast_captions = high_contrast_captions \
				and caption.get_theme_color("font_color") == Color.WHITE \
				and caption.get_theme_constant("outline_size") == 2
	else:
		var original_accessible_story := _story_label(stage)
		high_contrast_captions = original_accessible_story.get_theme_color("font_color") == Color.WHITE \
			and original_accessible_story.get_theme_constant("outline_size") == 2
	_check("high contrast restores white outlined copy and retains the same readable layout",
		high_contrast_captions and _reading_layout_fits(stage)
		and _illustration_captions_fit(stage, 1.4, true))
	_check("high contrast removes paper button overrides so native contrast remains visible",
		not ink_enabled or not advance_button.has_theme_stylebox_override("normal"))
	stage.apply_accessibility_preferences(1.4, false)
	await get_tree().process_frame
	_check("turning high contrast off restores paper button styling",
		not ink_enabled or advance_button.has_theme_stylebox_override("normal"))
	if layout_only:
		await _test_story_viewport(stage)
		for beat_index in range(beats.size()):
			stage.set("_beat", beat_index)
			stage.set("_detail", "")
			stage.call("_refresh")
			await get_tree().process_frame
			_check("140% body and progress fit for return-home beat " + str(beat_index),
				_reading_layout_fits(stage)
				and (stage.get_node("Status") as Label).text.begins_with("%d/7 " % (beat_index + 1)))
			var final_beat := beat_index == beats.size() - 1
			var expected_prompt := "轻按结束演出，返回地图。" if final_beat else "轻按继续，观看下一幕。"
			var expected_button := "结束演出" if final_beat else "继续"
			_check("status guidance matches the action on return-home beat " + str(beat_index),
				(stage.get_node("Status") as Label).text == "%d/7 · %s" % [beat_index + 1, expected_prompt]
				and (stage.get_node("Advance") as Button).text == expected_button)
			stage.call("_inspect_current")
			await get_tree().process_frame
			_check("140% inspected detail fits for return-home beat " + str(beat_index), _reading_layout_fits(stage))
		stage.queue_free()
		await get_tree().process_frame
		await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
		print("FRM_RETURN_HOME_RESULT passed=%d failed=%d" % [_passed, _failures.size()])
		get_tree().quit(0 if _failures.is_empty() else 2)
		return

	stage.pause_stage()
	_check("pause suspends the stage sound with NPS lifecycle", stage.state == "paused"
		and stage.get_node("ProceduralAmbience").stream_paused)
	stage.resume_stage()
	_check("resume restores presentation without duplicating the cue", stage.state == "playing"
		and not stage.get_node("ProceduralAmbience").stream_paused and cue_ids.size() == 1)

	stage.get_node("Inspect").emit_signal("pressed")
	await get_tree().process_frame
	_check("inspection reveals local text and emits a cue only", cue_ids.size() == 2
		and cue_ids[1] == str(beats[0].get("inspect_cue_id", ""))
		and not stage.get_node("Detail").text.is_empty()
		and interactions.is_empty())
	_check("140% inspected detail stays fully inside its paper strip and above the action row",
		_reading_layout_fits(stage))

	for beat_index in range(1, beats.size()):
		stage.get_node("Advance").emit_signal("pressed")
		await get_tree().process_frame
		_check("advance presents source beat %02d" % beat_index,
			stage.state == "playing"
			and stage.get_node("Title").text == str(beats[beat_index].get("title", "")).split("｜")[-1]
			and stage.get_node("Status").text.begins_with("%d/7 " % (beat_index + 1))
			and cue_ids.back() == str(beats[beat_index].get("cue_id", "")))
		if beat_index == 1:
			var gate_panel := Rect2(Vector2(18, 66), Vector2(306, 178))
			var gate_polygons: Array[PackedVector2Array] = [
				stage.call("_gate_distant_terrain_polygon", gate_panel),
				stage.call("_gate_foreground_terrain_polygon", gate_panel)
			]
			var gate_polygons_valid := true
			for polygon: PackedVector2Array in gate_polygons:
				var triangles := Geometry2D.triangulate_polygon(polygon)
				var twice_area := 0.0
				for point_index in range(polygon.size()):
					var point: Vector2 = polygon[point_index]
					var next_point: Vector2 = polygon[(point_index + 1) % polygon.size()]
					twice_area += point.x * next_point.y - next_point.x * point.y
				gate_polygons_valid = gate_polygons_valid and polygon.size() >= 3 \
					and absf(twice_area) > 1.0 \
					and triangles.size() == (polygon.size() - 2) * 3 \
					and polygon[-1].is_equal_approx(gate_panel.position + Vector2(0, gate_panel.size.y))
			_check("gate departure terrain closes at the lower-left and triangulates without self-intersection",
				gate_polygons.size() == 2 and gate_polygons_valid)
			await get_tree().process_frame
		_check("140% layout remains legible on source beat " + str(beat_index),
			_reading_layout_fits(stage))
		if beat_index == 3:
			_check("future timecard explicitly separates narration from Han's present knowledge",
				_story_label(stage).text.contains("不作即时游玩")
				and stage.get_node("SourceNote").text.contains("多年后 · 旁白"))
		if beat_index == 4:
			var carriage_points: PackedVector2Array = stage.call(
				"_carriage_terrain_polygon", Rect2(Vector2(18, 66), Vector2(306, 178)))
			var carriage_triangles := Geometry2D.triangulate_polygon(carriage_points)
			var carriage_twice_area := 0.0
			for point_index in range(carriage_points.size()):
				var point: Vector2 = carriage_points[point_index]
				var next_point: Vector2 = carriage_points[(point_index + 1) % carriage_points.size()]
				carriage_twice_area += point.x * next_point.y - next_point.x * point.y
			_check("five-day carriage terrain has nonzero area and triangulates without self-intersection",
				carriage_points.size() >= 3
				and absf(carriage_twice_area) > 1.0
				and carriage_triangles.size() == (carriage_points.size() - 2) * 3)
			await get_tree().process_frame
		if beat_index == 5:
			if OS.get_cmdline_user_args().has("--capture-return-home-wedding"):
				await get_tree().process_frame
				await RenderingServer.frame_post_draw
				var wedding_frame := get_viewport().get_texture().get_image()
				var wedding_capture_error := wedding_frame.save_png("user://r2r-return-home-wedding-integrated.png")
				_check("integrated wedding tableau capture saves from live viewport",
					wedding_frame.get_width() > 0 and wedding_frame.get_height() > 0
					and wedding_capture_error == OK)
			_check("minor sister stays a nonsexual distant figure and is not offered as an NPC interaction",
				_story_label(stage).text.contains("十六七岁")
				and str(beats[5].get("detail", "")).contains("不增添")
				and interactions.is_empty())
			stage.set("_beat_elapsed", 0.0)
			var camera_start: float = stage.call("_wedding_camera_zoom")
			stage.set("_beat_elapsed", 1.6)
			var camera_end: float = stage.call("_wedding_camera_zoom")
			_check("wedding camera gently pushes in while keeping the full distant tableau", camera_end > camera_start
				and camera_end <= 1.05)
			stage.set("_beat_elapsed", 0.0)
			var peek_start: Vector2 = stage.call("_observer_position_local")
			stage.set("_beat_elapsed", 1.15)
			var peek_end: Vector2 = stage.call("_observer_position_local")
			_check("Han's peek stays by the tree and well short of the family doorway",
				peek_end.x > peek_start.x and peek_start.x >= 36.0 and peek_end.x <= 44.0
				and 128.0 + (peek_end.y + 22.0 - 128.0) * camera_end <= 178.0
				and peek_start.distance_to(Vector2(173.0, 164.0)) > 100.0
				and peek_end.distance_to(Vector2(173.0, 164.0)) > 100.0)
			if capture_requested:
				stage.set("_beat_elapsed", 0.9)
				stage.queue_redraw()
				await get_tree().process_frame
				await get_tree().process_frame
				_capture_viewport("return-home-wedding.png")
		if beat_index == 6:
			stage.set("_beat_elapsed", 0.0)
			var walk_start: Dictionary = stage.call("_walkaway_pose")
			stage.set("_beat_elapsed", 1.3)
			var walk_middle: Dictionary = stage.call("_walkaway_pose")
			stage.set("_beat_elapsed", 3.2)
			var walk_end: Dictionary = stage.call("_walkaway_pose")
			_check("closing image walks up the road, recedes, and settles into a still silhouette",
				Vector2(walk_start["position"]).y > Vector2(walk_end["position"]).y
				and float(walk_start["scale"]) > float(walk_end["scale"])
				and absf(float(walk_middle["gait_phase"])) > 0.1
				and is_zero_approx(float(walk_end["gait_phase"])))
			if capture_requested:
				stage.set("_beat_elapsed", 1.8)
				stage.queue_redraw()
				await get_tree().process_frame
				await get_tree().process_frame
				_capture_viewport("return-home-walk-away.png")
	stage.get_node("Advance").emit_signal("pressed")
	_check("completion is presentation-only and does not mutate the supplied event context",
		stage.state == "completed" and outcomes == ["completed"]
		and stage.get_node("Status").text == "7/7 · 轻按结束演出，返回地图。"
		and stage.get_node("Advance").text == "结束演出"
		and interactions.is_empty() and supplied_context == original_context)
	_check("all beats produce stable cue IDs with no Host interaction request", cue_ids.size() == 8
		and cue_ids[0] == str(beats[0].get("cue_id", ""))
		and cue_ids.back() == str(beats[6].get("cue_id", ""))
		and interactions.is_empty())
	stage.cleanup_stage()
	_check("cleanup resets presentation-only progress to the first beat",
		stage.state == "detached" and int(stage.get("_beat")) == 0
		and stage.get_node("Status").text.begins_with("1/7 "))
	stage.queue_free()
	await get_tree().process_frame

	var skipped := await _new_stage()
	var skip_outcomes: Array[String] = []
	skipped.presentation_finished.connect(func(outcome: String, _token: String) -> void: skip_outcomes.append(outcome))
	skipped.play_stage()
	skipped.skip_stage()
	_check("skip emits only presentation outcome for Integrator skip_and_resolve policy",
		skipped.state == "skipped" and skip_outcomes == ["skipped"]
		and skipped.get_script().get_script_constant_map().get("SKIP_POLICY") == "skip_and_resolve")
	skipped.queue_free()
	await get_tree().process_frame

	var aborted := await _new_stage()
	var abort_outcomes: Array[String] = []
	aborted.presentation_finished.connect(func(outcome: String, _token: String) -> void: abort_outcomes.append(outcome))
	aborted.play_stage()
	aborted.abort_stage()
	_check("abort restores local audio and reports no story settlement", aborted.state == "aborted"
		and abort_outcomes == ["aborted"] and aborted.get_node("ProceduralAmbience").stream_paused == false)
	aborted.cleanup_stage()
	aborted.queue_free()
	await get_tree().process_frame
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())

	print("FRM_RETURN_HOME_RESULT passed=%d failed=%d" % [_passed, _failures.size()])
	get_tree().quit(0 if _failures.is_empty() else 2)

func _reading_layout_fits(stage: NPSStage) -> bool:
	var header := stage.get_node("Header") as Label
	var title := stage.get_node("Title") as Label
	var story := _story_label(stage)
	var story_viewport := stage.get_node("StoryViewport") as ScrollContainer
	var source_note := stage.get_node("SourceNote") as Label
	var status := stage.get_node("Status") as Label
	var detail := stage.get_node("Detail") as Label
	var inspect := stage.get_node("Inspect") as Button
	var advance := stage.get_node("Advance") as Button
	for caption in [header, title, story, source_note, status, detail]:
		if caption.get_line_count() != caption.get_visible_line_count():
			return false
		if _measured_caption_height(caption) > caption.size.y:
			return false
	return _captions_do_not_overlap(header, title) \
		and _captions_do_not_overlap(title, story_viewport) \
		and _captions_do_not_overlap(story_viewport, source_note) \
		and _captions_do_not_overlap(source_note, status) \
		and _captions_do_not_overlap(status, detail) \
		and _caption_does_not_overlap_button(detail, advance) \
		and inspect.position.y == advance.position.y

func _illustration_captions_fit(stage: NPSStage, scale_factor: float, high_contrast: bool) -> bool:
	var cases: Array[Dictionary] = [
		{"visual": "talisman_limits", "private_trial": false},
		{"visual": "gate_departure", "private_trial": false},
		{"visual": "gate_departure", "private_trial": true},
		{"visual": "medicine_letter", "private_trial": false},
		{"visual": "later_years_timecard", "private_trial": false},
		{"visual": "later_years_timecard", "private_trial": true},
		{"visual": "five_day_carriage", "private_trial": false},
		{"visual": "five_day_carriage", "private_trial": true},
		{"visual": "distant_family_wedding", "private_trial": false},
		{"visual": "walk_away", "private_trial": false}
	]
	var panel := Rect2(Vector2.ZERO, Vector2(306, 178))
	for entry: Dictionary in cases:
		var captions: Array = stage.call("_illustration_caption_specs",
			str(entry["visual"]), bool(entry["private_trial"]))
		if captions.is_empty():
			return false
		for caption: Dictionary in captions:
			var layout: Dictionary = stage.call("_illustration_caption_layout", panel,
				caption["at"], str(caption["text"]), int(caption["base_size"]))
			var expected_font_size := maxi(1, roundi(float(caption["base_size"]) * scale_factor))
			var expected_ink := Color.WHITE if high_contrast else Color("f4ead4")
			if not bool(layout.get("fits", false)) \
				or int(layout.get("font_size", 0)) != expected_font_size \
				or int(layout.get("outline_size", -1)) != (2 if high_contrast else 0) \
				or Color(layout.get("ink", Color.TRANSPARENT)) != expected_ink:
				return false
	return true

func _captions_do_not_overlap(first: Control, second: Control) -> bool:
	var first_rect := Rect2(first.position, first.size)
	var second_rect := Rect2(second.position, second.size)
	if first_rect.end.x <= second_rect.position.x or second_rect.end.x <= first_rect.position.x:
		return true
	var first_bottom := _caption_bottom(first) if first is Label else first_rect.end.y
	var second_bottom := _caption_bottom(second) if second is Label else second_rect.end.y
	return first_bottom <= second.position.y or second_bottom <= first.position.y

func _story_label(stage: NPSStage) -> Label:
	return stage.get_node("StoryViewport/Content/Story") as Label

func _test_story_viewport(stage: NPSStage) -> void:
	var scroll := stage.get_node("StoryViewport") as ScrollContainer
	var story := _story_label(stage)
	var story_content := stage.get_node("StoryViewport/Content") as VBoxContainer
	var source_note := stage.get_node("SourceNote") as Label
	var status := stage.get_node("Status") as Label
	stage.set("_beat", 0)
	stage.set("_detail", "")
	stage.call("_refresh")
	stage.apply_accessibility_preferences(1.0, false)
	await get_tree().process_frame
	await get_tree().process_frame
	var short_scrollbar := scroll.get_v_scroll_bar()
	_check("100% short story retains the full copy without an unnecessary scrollbar",
		story.text == str(stage.call("_player_story", stage.call("_current_beat")))
		and short_scrollbar.max_value <= short_scrollbar.page + 0.5
		and not short_scrollbar.is_visible_in_tree())
	stage.set("_beat", 3)
	stage.call("_refresh")
	stage.apply_accessibility_preferences(1.4, true)
	scroll.queue_sort()
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var scrollbar := scroll.get_v_scroll_bar()
	var viewport_rect := scroll.get_global_rect()
	var note_rect := source_note.get_global_rect()
	var status_rect := status.get_global_rect()
	_check("140% high-contrast story keeps the complete original summary in a taller scroll child",
		story.text == str(stage.call("_player_story", stage.call("_current_beat")))
		and story.text.ends_with("记录。")
		and story.get_line_count() > 0
		and story.get_combined_minimum_size().y > scroll.size.y
		and scrollbar.max_value > scrollbar.page
		and scrollbar.is_visible_in_tree()
		and scroll.mouse_filter == Control.MOUSE_FILTER_STOP
		and story_content.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and story.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	_check("story viewport stays above fixed source and status rows",
		viewport_rect.end.y <= note_rect.position.y + 0.5
		and note_rect.end.y <= status_rect.position.y + 0.5)
	scroll.scroll_vertical = roundi(scrollbar.max_value)
	await get_tree().process_frame
	var last_line_bottom := story.get_global_rect().position.y \
		+ float(story.get_line_count() * story.get_line_height())
	_check("140% high-contrast scroll reaches the final story line without covering its time note",
		scroll.scroll_vertical > 0
		and last_line_bottom <= scroll.get_global_rect().end.y + 1.0
		and story.get_global_rect().end.y <= scroll.get_global_rect().end.y + 1.0
		and source_note.get_global_rect().position.y >= scroll.get_global_rect().end.y - 0.5)
	stage.set("_beat", 0)
	stage.call("_refresh")
	stage.apply_accessibility_preferences(1.4, false)
	await get_tree().process_frame

func _caption_does_not_overlap_button(caption: Label, button: Button) -> bool:
	var caption_rect := Rect2(caption.position, caption.size)
	var button_rect := Rect2(button.position, button.size)
	if caption_rect.end.x <= button_rect.position.x or button_rect.end.x <= caption_rect.position.x:
		return true
	return _caption_bottom(caption) <= button.position.y or button_rect.end.y <= caption.position.y

func _caption_bottom(caption: Label) -> float:
	return caption.position.y + _measured_caption_height(caption)

func _measured_caption_height(caption: Label) -> float:
	return float(caption.get_line_count() * caption.get_line_height()) \
		+ float(caption.get_theme_constant("outline_size"))

func _capture_viewport(file_name: String) -> void:
	var output_path := OS.get_user_data_dir().path_join(file_name)
	var image := get_viewport().get_texture().get_image()
	var save_error := image.save_png(output_path)
	_check("rendered screenshot saved: " + file_name, save_error == OK)
	if save_error == OK:
		print("FRM_RETURN_HOME_SCREENSHOT ", output_path)

func _test_rh05_private_trial() -> void:
	const RH05_ENV := "FRM_NPS_RETURN_HOME_RH05_TRIAL"
	const RH05_HD_PATH := "internal_art/nps-return-home-dot01/rh05_still_612x356_v01.png"
	const RH05_HD_SHA256 := "c985cb8da1529760dcff2ba426dd0b7a879b78b0ebbc81911ad7dfe5bc64f476"
	const RH05_FALLBACK_PATH := "internal_art/nps-return-home-dot01/rh05_still_306x178_v01.png"
	const RH05_FALLBACK_SHA256 := "f4334af198b11896e592ec72e19a3ac1685623f37e1c894027cba7774e26f306"
	var previous_rh05 := OS.get_environment(RH05_ENV)
	var project_root := ProjectSettings.globalize_path("res://")
	var hd_source_path := project_root.path_join(RH05_HD_PATH)
	var fallback_source_path := project_root.path_join(RH05_FALLBACK_PATH)
	var hd_source_exists := FileAccess.file_exists(hd_source_path)
	var fallback_source_exists := FileAccess.file_exists(fallback_source_path)
	var hd_source_bytes := _read_project_bytes("res://" + RH05_HD_PATH)
	var fallback_source_bytes := _read_project_bytes("res://" + RH05_FALLBACK_PATH)
	var hd_source_valid := not hd_source_bytes.is_empty() and FileAccess.get_sha256(hd_source_path).to_lower() == RH05_HD_SHA256
	var fallback_source_valid := not fallback_source_bytes.is_empty() and FileAccess.get_sha256(fallback_source_path).to_lower() == RH05_FALLBACK_SHA256
	var fixture_root := OS.get_user_data_dir().path_join("return-home-rh05-trial-%d" % Time.get_ticks_usec())
	var hd_fixture_path := fixture_root.path_join(RH05_HD_PATH)
	var fallback_fixture_path := fixture_root.path_join(RH05_FALLBACK_PATH)
	var hd_fixture_ready := false
	var fallback_fixture_ready := false
	if hd_source_valid:
		hd_fixture_ready = DirAccess.make_dir_recursive_absolute(hd_fixture_path.get_base_dir()) == OK \
			and _write_bytes(hd_fixture_path, hd_source_bytes)
	if fallback_source_valid:
		fallback_fixture_ready = DirAccess.make_dir_recursive_absolute(fallback_fixture_path.get_base_dir()) == OK \
			and _write_bytes(fallback_fixture_path, fallback_source_bytes)
	if hd_source_exists:
		_check("RH05 HD source SHA and isolated fixture are valid", hd_source_valid and hd_fixture_ready)
	else:
		print("FRM_RETURN_HOME_PRIVATE_ART_ON_NOT_VERIFIED sidecar_missing=rh05_still_612x356_v01.png")
	if fallback_source_exists:
		_check("RH05 306 fallback SHA and isolated fixture are valid", fallback_source_valid and fallback_fixture_ready)
	else:
		print("FRM_RETURN_HOME_PRIVATE_ART_ON_NOT_VERIFIED sidecar_missing=rh05_still_306x178_v01.png")
	OS.set_environment(RH05_ENV, "")
	var disabled_stage := await _new_stage()
	_check("RH05 stays disabled when its private trial flag is off",
		disabled_stage.get("_rh05_trial_texture") == null)
	var source_code := str(disabled_stage.get_script().source_code)
	var label_start := source_code.find("func _draw_rh05_trial_label")
	var helper_end := source_code.find("func _load_hd_or_fallback_trial", label_start)
	var rh05_label_source := source_code.substr(label_start, helper_end - label_start) \
		if label_start >= 0 and helper_end > label_start else ""
	var carriage_start := source_code.find("\"five_day_carriage\":")
	var wedding_start := source_code.find("\"distant_family_wedding\":", carriage_start)
	var carriage_branch := source_code.substr(carriage_start, wedding_start - carriage_start) \
		if carriage_start >= 0 and wedding_start > carriage_start else ""
	var beat_visuals: Array[String] = []
	for beat: Dictionary in disabled_stage.get("_beats"):
		beat_visuals.append(str(beat.get("visual", "")))
	_check("RH05 replaces only the five-day procedural cart and keeps that animation as fallback",
		beat_visuals.count("five_day_carriage") == 1 and beat_visuals.size() > 4
		and beat_visuals[4] == "five_day_carriage"
		and carriage_branch.contains("if _rh05_trial_texture != null:")
		and carriage_branch.contains("draw_texture_rect(_rh05_trial_texture, panel, false)")
		and carriage_branch.contains("_draw_rh05_trial_label(panel)")
		and carriage_branch.contains("_draw_carriage(panel)"))
	var rh05_loader_start := source_code.find("func _load_rh05_trial")
	var rh05_clear_index := source_code.find("_rh05_trial_texture = null", rh05_loader_start)
	var rh05_flag_index := source_code.find("if OS.get_environment(\"FRM_NPS_RETURN_HOME_RH05_TRIAL\")", rh05_loader_start)
	var rh05_loader_clears_before_flag := rh05_clear_index >= 0 and rh05_flag_index > rh05_clear_index
	disabled_stage.queue_free()
	await get_tree().process_frame

	OS.set_environment(RH05_ENV, "1")
	var trial_stage := await _new_stage()
	var missing_root := fixture_root.path_join("missing-root")
	trial_stage.call("_load_rh05_trial", missing_root)
	var missing_override_uses_procedural := trial_stage.get("_rh05_trial_texture") == null \
		and carriage_branch.contains("_draw_carriage(panel)")

	trial_stage.set("_beat", 4)
	trial_stage.apply_accessibility_preferences(1.4, true)
	trial_stage.call("_refresh")
	await get_tree().process_frame
	_check("RH05 keeps its fixed panel and native caption readable at 140% high contrast",
		_illustration_captions_fit(trial_stage, 1.4, true)
		and source_code.contains("var panel := Rect2(18, 66, 306, 178)")
		and rh05_label_source.contains("_illustration_caption_specs(\"five_day_carriage\", true)")
		and rh05_label_source.contains("_draw_illustration_caption_backplate(panel, captions[0], Vector2(7, 7))"))

	if hd_source_valid:
		trial_stage.call("_load_rh05_trial", fixture_root)
		var hd_texture := trial_stage.get("_rh05_trial_texture") as Texture2D
		_check("valid RH05 selects the checked 612x356 still only for the five-day cue",
			hd_texture != null and hd_texture.get_size() == Vector2(612, 356)
			and str(trial_stage.call("_current_beat").get("visual", "")) == "five_day_carriage"
			and carriage_branch.contains("draw_texture_rect(_rh05_trial_texture, panel, false)"))

	if FileAccess.file_exists(hd_fixture_path):
		DirAccess.remove_absolute(hd_fixture_path)
	trial_stage.call("_load_rh05_trial", fixture_root)
	var fallback_texture := trial_stage.get("_rh05_trial_texture") as Texture2D
	var missing_hd_uses_fallback := false
	if fallback_source_valid:
		missing_hd_uses_fallback = fallback_texture != null and fallback_texture.get_size() == Vector2(306, 178)
	else:
		print("FRM_RETURN_HOME_PRIVATE_ART_ON_NOT_VERIFIED reason=306x178_fallback_sidecar_missing_or_invalid")
		missing_hd_uses_fallback = fallback_texture == null and carriage_branch.contains("_draw_carriage(panel)")

	var corrupt_hd_bytes := PackedByteArray([0, 1, 2, 3])
	var corrupt_hd_written := DirAccess.make_dir_recursive_absolute(hd_fixture_path.get_base_dir()) == OK \
		and _write_bytes(hd_fixture_path, corrupt_hd_bytes)
	trial_stage.call("_load_rh05_trial", fixture_root)
	var bad_hd_texture := trial_stage.get("_rh05_trial_texture") as Texture2D
	var bad_hd_uses_fallback := false
	if fallback_source_valid:
		bad_hd_uses_fallback = corrupt_hd_written and bad_hd_texture != null and bad_hd_texture.get_size() == Vector2(306, 178)
	else:
		bad_hd_uses_fallback = corrupt_hd_written and bad_hd_texture == null and carriage_branch.contains("_draw_carriage(panel)")

	if FileAccess.file_exists(hd_fixture_path):
		DirAccess.remove_absolute(hd_fixture_path)
	if FileAccess.file_exists(fallback_fixture_path):
		DirAccess.remove_absolute(fallback_fixture_path)
	trial_stage.call("_load_rh05_trial", fixture_root)
	var both_missing_use_procedural := trial_stage.get("_rh05_trial_texture") == null \
		and carriage_branch.contains("_draw_carriage(panel)")
	_check("missing override and both missing sidecars select procedural carriage",
		missing_override_uses_procedural and both_missing_use_procedural)
	_check("missing or bad RH05 HD selects the available fallback",
		missing_hd_uses_fallback and bad_hd_uses_fallback)

	if hd_source_valid:
		_write_bytes(hd_fixture_path, hd_source_bytes)
		trial_stage.call("_load_rh05_trial", fixture_root)
	elif fallback_source_valid:
		_write_bytes(fallback_fixture_path, fallback_source_bytes)
		trial_stage.call("_load_rh05_trial", fixture_root)
	else:
		trial_stage.set("_rh05_trial_texture", ImageTexture.create_from_image(
			Image.create(1, 1, false, Image.FORMAT_RGBA8)))
	var loaded_before_disable := trial_stage.get("_rh05_trial_texture") is Texture2D
	OS.set_environment(RH05_ENV, "")
	trial_stage.call("_load_rh05_trial", fixture_root)
	_check("turning RH05 off on the same stage clears its image and restores fallback",
		rh05_loader_clears_before_flag and loaded_before_disable
		and trial_stage.get("_rh05_trial_texture") == null
		and carriage_branch.contains("_draw_carriage(panel)"))
	trial_stage.cleanup_stage()
	_check("cleanup releases the stage-local RH05 still before the next prepare",
		trial_stage.get("_rh05_trial_texture") == null)
	trial_stage.prepare({"event_id": EVENT_ID, "map_id": MAP_ID, "token": "return-home:rh05-reprepare"}, null, {})
	_check("a fresh prepare after cleanup remains on the procedural branch with trial flag off",
		trial_stage.state == "ready" and int(trial_stage.get("_beat")) == 0
		and trial_stage.get("_rh05_trial_texture") == null
		and str(trial_stage.call("_current_beat").get("visual", "")) == "talisman_limits")
	trial_stage.cleanup_stage()
	trial_stage.queue_free()
	await get_tree().process_frame

	OS.set_environment(RH05_ENV, previous_rh05)
	if FileAccess.file_exists(hd_fixture_path):
		DirAccess.remove_absolute(hd_fixture_path)
	if FileAccess.file_exists(fallback_fixture_path):
		DirAccess.remove_absolute(fallback_fixture_path)
	DirAccess.remove_absolute(hd_fixture_path.get_base_dir())
	DirAccess.remove_absolute(fixture_root.path_join("internal_art"))
	DirAccess.remove_absolute(fixture_root)

func _test_private_hd_trial_fallbacks() -> void:
	const RH02_ENV := "FRM_NPS_RETURN_HOME_RH02_TRIAL"
	const RH04_ENV := "FRM_NPS_RETURN_HOME_RH04_TRIAL"
	const RH02_HD := "internal_art/nps-return-home-hd-dot01/rh02_still_612x356_v01.png"
	const RH04_HD := "internal_art/nps-return-home-hd-dot01/rh04_still_612x356_v01.png"
	const RH02_OLD := "internal_art/nps-return-home-dot01/rh02_still_306x178_v01.png"
	const RH04_OLD := "internal_art/nps-return-home-dot01/rh04_still_306x178_v01.png"
	var previous_rh02 := OS.get_environment(RH02_ENV)
	var previous_rh04 := OS.get_environment(RH04_ENV)
	OS.set_environment(RH02_ENV, "")
	OS.set_environment(RH04_ENV, "")
	var fixture_root := OS.get_user_data_dir().path_join("return-home-hd-loader-%d" % Time.get_ticks_usec())
	var fixture_paths := [RH02_HD, RH04_HD, RH02_OLD, RH04_OLD]
	var fixture_ready := true
	for relative_path in fixture_paths:
		var source_bytes := _read_project_bytes("res://" + relative_path)
		fixture_ready = fixture_ready and not source_bytes.is_empty()
		var destination := fixture_root.path_join(relative_path)
		var parent_dir := destination.get_base_dir()
		if DirAccess.make_dir_recursive_absolute(parent_dir) != OK:
			fixture_ready = false
		if source_bytes.is_empty() or not _write_bytes(destination, source_bytes):
			fixture_ready = false
	_check("HD/fallback fixture uses the local ignored source assets", fixture_ready)
	if not fixture_ready:
		OS.set_environment(RH02_ENV, previous_rh02)
		OS.set_environment(RH04_ENV, previous_rh04)
		return

	var stage := StageScene.instantiate() as FRMReturnHomeStage
	add_child(stage)
	await get_tree().process_frame
	_check("private HD art is disabled when its original trial flag is off",
		stage.get("_rh02_trial_texture") == null and stage.get("_rh04_trial_texture") == null)
	_check("both HD and legacy images keep the original logical panel bounds",
		str(stage.get_script().source_code).contains("var panel := Rect2(18, 66, 306, 178)")
		and str(stage.get_script().source_code).contains("draw_texture_rect(_rh02_trial_texture, panel, false)")
		and str(stage.get_script().source_code).contains("draw_texture_rect(_rh04_trial_texture, panel, false)"))

	OS.set_environment(RH02_ENV, "1")
	OS.set_environment(RH04_ENV, "1")
	stage.call("_load_rh02_trial", fixture_root)
	stage.call("_load_rh04_trial", fixture_root)
	var rh02_texture := stage.get("_rh02_trial_texture") as Texture2D
	var rh04_texture := stage.get("_rh04_trial_texture") as Texture2D
	_check("enabled RH02 selects the SHA-checked 612x356 HD image first",
		rh02_texture != null and rh02_texture.get_size() == Vector2(612, 356))
	_check("enabled RH04 selects the SHA-checked 612x356 HD image first",
		rh04_texture != null and rh04_texture.get_size() == Vector2(612, 356))

	# Put valid legacy PNG bytes at the HD paths. Their SHA and dimensions cannot
	# satisfy the HD contract, so the same enabled loader must choose the old art.
	var rh02_old_bytes := _read_project_bytes("res://" + RH02_OLD)
	var rh04_old_bytes := _read_project_bytes("res://" + RH04_OLD)
	var corrupt_fixture_written := _write_bytes(fixture_root.path_join(RH02_HD), rh02_old_bytes)
	corrupt_fixture_written = _write_bytes(fixture_root.path_join(RH04_HD), rh04_old_bytes) and corrupt_fixture_written
	stage.call("_load_rh02_trial", fixture_root)
	stage.call("_load_rh04_trial", fixture_root)
	rh02_texture = stage.get("_rh02_trial_texture") as Texture2D
	rh04_texture = stage.get("_rh04_trial_texture") as Texture2D
	_check("bad RH02 HD SHA/size falls back to the checked 306x178 source", corrupt_fixture_written
		and rh02_texture != null and rh02_texture.get_size() == Vector2(306, 178))
	_check("bad RH04 HD SHA/size falls back to the checked 306x178 source", corrupt_fixture_written
		and rh04_texture != null and rh04_texture.get_size() == Vector2(306, 178))

	stage.set("_rh02_trial_texture", null)
	stage.set("_rh04_trial_texture", null)
	stage.queue_free()
	await get_tree().process_frame
	for relative_path in fixture_paths:
		DirAccess.remove_absolute(fixture_root.path_join(relative_path))
	DirAccess.remove_absolute(fixture_root.path_join("internal_art/nps-return-home-hd-dot01"))
	DirAccess.remove_absolute(fixture_root.path_join("internal_art/nps-return-home-dot01"))
	DirAccess.remove_absolute(fixture_root.path_join("internal_art"))
	DirAccess.remove_absolute(fixture_root)
	OS.set_environment(RH02_ENV, previous_rh02)
	OS.set_environment(RH04_ENV, previous_rh04)

func _read_project_bytes(path: String) -> PackedByteArray:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return PackedByteArray()
	var bytes := file.get_buffer(file.get_length())
	file.close()
	return bytes

func _write_bytes(path: String, bytes: PackedByteArray) -> bool:
	if bytes.is_empty():
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_buffer(bytes)
	file.close()
	return true
