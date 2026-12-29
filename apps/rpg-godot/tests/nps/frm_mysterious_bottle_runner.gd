extends Node
## Focused source, fallback, lifecycle and no-effect checks for the CH0011-CH0014 package.

var _passed := 0
var _failures: Array[String] = []
const CAPTURE_SIZE := Vector2i(640, 360)
const CAPTURE_DIRECTORY := "user://r2r-eu02-a01-trial"
const SEALED_CAPTURE_DIRECTORY := "user://r2r-bottle-sealed"
const BOTTLE_CUE_FLAG := "FRM_NPS_EU02_BOTTLE_CUES_DOT01_TRIAL"
const BOTTLE_CUE_ROOT := "FRM_NPS_EU02_BOTTLE_CUES_DOT01_ROOT"
const BOTTLE_CUE_AUDIO_DIR := "res://internal_art/audio-eu02-bottle-cues-dot01/audio"
const A01_TRIAL_FLAG := "FRM_NPS_EU02_A01_TRIAL"
const A01_TRIAL_ROOT := "FRM_NPS_EU02_A01_ROOT"
const A01_RUNNER_ROOT_ENV := "FRM_NPS_EU02_A01_RUNNER_ROOT"
const A01_ASSET_ROOT := "res://internal_art"
const FRM_PRIVATE_ART_LOADER := preload("res://scripts/frm/frm_private_art_loader.gd")
var map_id := "frm_map_shenshou_valley"
var campaign: CampaignStateProbe
var targets: Array[Dictionary] = []


class CampaignStateProbe extends Node:
	var bottle_nights_observed := 0
	var sealed_bottle_examined := false
	var green_drop_seen := false

	func has_flag(flag: String) -> bool:
		match flag:
			"frm_bottle_sealed_examined":
				return sealed_bottle_examined
			"frm_bottle_green_drop_seen":
				return green_drop_seen
			_:
				return false

func _ready() -> void:
	get_window().size = CAPTURE_SIZE
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_BOTTLE_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_BOTTLE_FAIL " + label)

func _run() -> void:
	if OS.get_cmdline_user_args().has("--audio-cues-only"):
		await _run_audio_cue_tests()
		return
	var original_a01_flag := OS.get_environment(A01_TRIAL_FLAG)
	var original_a01_root := OS.get_environment(A01_TRIAL_ROOT)
	OS.set_environment(A01_TRIAL_FLAG, "0")
	OS.set_environment(A01_TRIAL_ROOT, "")
	var manifest_path := "res://content/narrative/frm_mysterious_bottle_cues.json"
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	_check("cue manifest parses", manifest is Dictionary)
	if manifest is Dictionary:
		_check("all art and sound remain internal and unlicensed", manifest.get("visual_asset_rights") == "local_internal_unlicensed" and manifest.get("audio_asset_rights") == "local_internal_unlicensed" and manifest.get("novel_adaptation_rights") == "internal_rnd_only_not_cleared_for_distribution")
		_check("manifest uses no external image or audio asset", (manifest.get("external_asset_refs", []) as Array).is_empty())
		var manifest_events: Dictionary = {}
		for event_value in manifest.get("events", []):
			if event_value is Dictionary:
				manifest_events[str(event_value.get("event_id", ""))] = event_value
		_check("sealed event ID is stable and maps CH0011-CH0012", manifest_events.has("frm_event_mysterious_bottle_sealed") and manifest_events["frm_event_mysterious_bottle_sealed"].get("source_chapters") == ["CH0011", "CH0012"] and manifest_events["frm_event_mysterious_bottle_sealed"].get("media") == ["text", "image", "music", "motion"])
		_check("green-liquid event ID is stable and maps CH0013-CH0014", manifest_events.has("frm_event_mysterious_bottle_green_liquid") and manifest_events["frm_event_mysterious_bottle_green_liquid"].get("source_chapters") == ["CH0013", "CH0014"] and manifest_events["frm_event_mysterious_bottle_green_liquid"].get("media") == ["text", "image", "music", "motion"])
		_check("both event definitions request zero stage-owned Host effects", manifest_events["frm_event_mysterious_bottle_sealed"].get("host_effects", []).is_empty() and manifest_events["frm_event_mysterious_bottle_green_liquid"].get("host_effects", []).is_empty())
		_check("night text preserves unknown liquid function", str(manifest_events["frm_event_mysterious_bottle_green_liquid"].get("beats", [])[3].get("body", "")).contains("用途未知"))
	await _verify_valley_night_visual()

	var prefs: UserPrefs = Globals.user_prefs
	var original_text_scale := prefs.ui_text_scale if prefs != null else 1.0
	var original_high_contrast := prefs.high_contrast_ui if prefs != null else false
	if prefs != null:
		prefs.ui_text_scale = 1.3
		prefs.high_contrast_ui = true
	var sealed := await _make_stage("res://scenes/nps/frm_mysterious_bottle_sealed.tscn", "frm_event_mysterious_bottle_sealed")
	if prefs != null:
		prefs.ui_text_scale = original_text_scale
		prefs.high_contrast_ui = original_high_contrast
	if sealed != null:
		var cues: Array[String] = []
		var outcomes: Array[String] = []
		var checkpoints: Array[String] = []
		sealed.cue_reached.connect(func(cue_id: String, _token: String) -> void: cues.append(cue_id))
		sealed.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
		sealed.interaction_requested.connect(func(checkpoint_id: String, _value: String, _token: String) -> void: checkpoints.append(checkpoint_id))
		var sealed_caption := sealed.get_node("Story") as Label
		_check("sealed object trial is limited to its authorized first sealed cue",
			bool(sealed.call("_can_draw_sealed_object_trial", "sealed_surface")) == (sealed.get("_trial_sealed_object") != null)
			and not bool(sealed.call("_can_draw_sealed_object_trial", "two_attempts"))
			and not bool(sealed.call("_can_draw_sealed_object_trial", "night_indoor"))
			and not bool(sealed.call("_can_draw_sealed_object_trial", "night_outdoor"))
			and not bool(sealed.call("_can_draw_sealed_object_trial", "unknown_glyphs")))
		sealed.set("performance_key", "night")
		_check("a night Stage cannot consume the sealed-only object even with the sealed visual key",
			not bool(sealed.call("_can_draw_sealed_object_trial", "sealed_surface")))
		var closed_candidate_loaded := sealed.get("_trial_sealed_object") != null
		_check("the separate closed-night contract covers exactly its three closed cues",
			bool(sealed.call("_can_draw_closed_night_trial", "night_indoor")) == closed_candidate_loaded
			and bool(sealed.call("_can_draw_closed_night_trial", "night_outdoor")) == closed_candidate_loaded
			and bool(sealed.call("_can_draw_closed_night_trial", "unknown_glyphs")) == closed_candidate_loaded
			and not bool(sealed.call("_can_draw_closed_night_trial", "opened_green_drop"))
			and not bool(sealed.call("_can_draw_closed_night_trial", "sealed_surface")))
		sealed.set("performance_key", "sealed")
		_check("the closed-night contract cannot leak into the sealed event",
			not bool(sealed.call("_can_draw_closed_night_trial", "night_indoor")))
		_check("saved large-text and high-contrast settings apply on bottle-stage creation",
			sealed_caption.get_theme_font_size("font_size") == 17
			and sealed_caption.get_theme_color("font_color") == Color.WHITE
			and sealed_caption.get_theme_constant("outline_size") == 2)
		sealed.apply_accessibility_preferences(1.0, false)
		var ink_ui = load("res://scripts/ui/frm_ui_ink_trial.gd")
		_check("bottle subtitle restores its authored base color when high contrast turns off",
			sealed_caption.get_theme_font_size("font_size") == 13
			and sealed_caption.get_theme_color("font_color") == (ink_ui.INK if ink_ui.enabled() else Color("f3eddc"))
			and not sealed_caption.has_theme_color_override("font_outline_color"))
		_check("bottle live controls reuse the existing paper kit only with the internal trial enabled",
			((sealed.get_node("Next") as Button).get_theme_stylebox("normal") is StyleBoxTexture) == ink_ui.enabled())
		var caption_backplate := sealed.get_node("CaptionBackplate") as Panel
		var sealed_detail := sealed.get_node("Detail") as Label
		_check("sealed fallback keeps its original side-by-side artwork and copy bounds",
			caption_backplate.position == Vector2(320, 78)
			and caption_backplate.size == Vector2(300, 216)
			and sealed_caption.position == Vector2(326, 86)
			and sealed_caption.size == Vector2(292, 112)
			and sealed_detail.position == Vector2(326, 203)
			and sealed_detail.size == Vector2(292, 58))
		var next_button := sealed.get_node("Next") as Button
		var inspect_button := sealed.get_node("Inspect") as Button
		_check("sealed fallback keeps its existing buttons available and focusable",
			next_button.get_theme_font_size("font_size") == 15
			and inspect_button.get_theme_font_size("font_size") == 15
			and inspect_button.focus_mode == Control.FOCUS_ALL
			and not next_button.disabled and not inspect_button.disabled)
		if ink_ui.enabled():
			_check("bottle observation detail uses the same readable ink as its paper caption",
				(sealed.get_node("Detail") as Label).get_theme_color("font_color") == ink_ui.INK)
			sealed.apply_accessibility_preferences(1.3, true)
			var high_contrast_caption_style := caption_backplate.get_theme_stylebox("panel") as StyleBoxFlat
			_check("bottle high contrast restores native controls and light observation detail",
				not (sealed.get_node("Next") as Button).has_theme_stylebox_override("normal")
				and (sealed.get_node("Detail") as Label).get_theme_color("font_color") == Color.WHITE
				and high_contrast_caption_style != null and high_contrast_caption_style.bg_color == Color.BLACK
				and high_contrast_caption_style.border_color == Color.WHITE)
		sealed.call("_refresh")
		sealed.apply_accessibility_preferences(original_text_scale, original_high_contrast)
		sealed.play_stage()
		_check("sealed performance starts with the right cue", sealed.state == "playing" and cues == ["frm_bottle_ch0011_shape"])
		_check("sealed Stage uses local original score data", sealed.get_node("ProceduralScore").stream is AudioStreamWAV)
		_check("readable player title and uncertainty show at start", sealed.get_node("Title").text == "瓶身近看" and sealed.get_node("Story").text.contains("瓶盖仍未松动"))
		_check("player-facing bottle panel shows story context without production notes",
			sealed.get_node("Source").text.contains("小瓶初探")
			and not sealed.get_node("Source").text.contains("内部演出")
			and not sealed.get_node("FallbackStatus").visible)
		sealed.get_node("Inspect").emit_signal("pressed")
		_check("sealed inspection reveals the sourced uncertainty while retaining the full story context",
			sealed_detail.text.contains("材质") and sealed_detail.visible
			and sealed_caption.visible and sealed.get_node("Inspect").text == "查看线索" and checkpoints.is_empty())
		_check("inspection emits a presentation cue only", cues.has("frm_bottle_ch0011_shape_inspected") and outcomes.is_empty())
		sealed.apply_accessibility_preferences(1.3, true)
		var story_line_count := sealed_caption.get_line_count()
		var detail_line_count := sealed_detail.get_line_count()
		_check("large-text sealed inspection keeps body and uncertainty within separate readable bounds",
			story_line_count <= 4 and detail_line_count <= 2
			and sealed_caption.get_minimum_size().y <= sealed_caption.size.y
			and sealed_detail.get_minimum_size().y <= sealed_detail.size.y
			and sealed_caption.position.y + sealed_caption.size.y <= sealed_detail.position.y
			and sealed_detail.position.y + sealed_detail.size.y <= next_button.position.y)
		if DisplayServer.get_name() == "headless":
			print("FRM_BOTTLE_INSPECTION_PREVIEW_SKIPPED headless display driver")
		else:
			await get_tree().process_frame
			var inspection_image := get_viewport().get_texture().get_image()
			var inspection_capture_dir := ProjectSettings.globalize_path(SEALED_CAPTURE_DIRECTORY)
			var inspection_capture_created := DirAccess.make_dir_recursive_absolute(inspection_capture_dir)
			var inspection_capture_path := inspection_capture_dir.path_join("sealed-inspection-readable.png")
			var inspection_capture_saved := (inspection_capture_created == OK or inspection_capture_created == ERR_ALREADY_EXISTS) \
				and inspection_image != null and inspection_image.save_png(inspection_capture_path) == OK
			_check("sealed inspection renders a readable large-text review frame", inspection_capture_saved)
			print("FRM_BOTTLE_INSPECTION_PREVIEW path=", inspection_capture_path,
				" story_lines=", story_line_count, " detail_lines=", detail_line_count)
		sealed.apply_accessibility_preferences(original_text_scale, original_high_contrast)
		sealed.pause_stage()
		_check("pause also pauses the authored score and disables local performance controls", sealed.state == "paused"
			and sealed.get_node("ProceduralScore").stream_paused
			and sealed.get_node("Inspect").disabled and sealed.get_node("Sound").disabled
			and sealed.get_node("Next").disabled and sealed.get_node("Skip").disabled)
		sealed.resume_stage()
		_check("resume restores the authored score and performance controls", sealed.state == "playing"
			and not sealed.get_node("ProceduralScore").stream_paused
			and not sealed.get_node("Inspect").disabled and not sealed.get_node("Sound").disabled
			and not sealed.get_node("Next").disabled and not sealed.get_node("Skip").disabled)
		sealed.get_node("Sound").emit_signal("pressed")
		_check("score can be silenced without blocking the story", sealed.get_node("Sound").text == "声音：静音" and not sealed.get_node("Next").disabled)
		sealed.get_node("Next").emit_signal("pressed")
		_check("Han and Zhang Tie's failed twists remain sealed", sealed.get("_beat") == 1 and sealed.get_node("Story").text.contains("没有打开"))
		_check("the next scene starts with a visible caption transition", sealed.get_node("Story").modulate.a < 1.0)
		sealed.pause_stage()
		var paused_caption_alpha: float = sealed.get_node("Story").modulate.a
		await get_tree().create_timer(0.15).timeout
		_check("caption entry stops while the Stage is paused", is_equal_approx(sealed.get_node("Story").modulate.a, paused_caption_alpha))
		sealed.resume_stage()
		await get_tree().create_timer(0.45).timeout
		_check("the scene caption becomes fully readable", is_equal_approx(sealed.get_node("Story").modulate.a, 1.0))
		sealed.get_node("Next").emit_signal("pressed")
		_check("hammer test preserves bottle with no damage", sealed.get("_beat") == 2 and sealed.get_node("Story").text.contains("没有留下锤印"))
		var hammer_head: Vector2 = sealed.call("_hammer_head_center_at", 0.5)
		var bottle_belly: Vector2 = sealed.call("_hammer_bottle_belly_contact")
		var hammer_rect := Rect2(hammer_head - Vector2(18, 9), Vector2(36, 18))
		var belly_rect := Rect2(bottle_belly - Vector2(7, 4), Vector2(14, 8))
		_check("tilted sealed bottle is staged on brick with its belly in the hammer strike path",
			absf(hammer_head.x - bottle_belly.x) < 10.0 and hammer_rect.intersects(belly_rect))
		var first_strike: Dictionary = sealed.call("_hammer_strike_at", 0.5)
		var second_strike: Dictionary = sealed.call("_hammer_strike_at", 1.39)
		var third_strike: Dictionary = sealed.call("_hammer_strike_at", 2.06)
		_check("hammer blows rise higher and fall faster without damaging the sealed bottle",
			int(first_strike["blow"]) == 1 and int(second_strike["blow"]) == 2
			and int(third_strike["blow"]) == 3
			and float(first_strike["impact"]) > 0.95
			and float(second_strike["impact"]) > 0.95
			and float(third_strike["impact"]) > 0.95
			and Vector2(sealed.call("_hammer_head_center_at", 0.0)).y
				> Vector2(sealed.call("_hammer_head_center_at", 1.0)).y
			and Vector2(sealed.call("_hammer_head_center_at", 1.0)).y
				> Vector2(sealed.call("_hammer_head_center_at", 1.78)).y)
		_check("the last blow presses the intact bottle behind the brick face",
			is_zero_approx(float(sealed.call("_hammer_embed_fraction_at", 0.0)))
			and is_equal_approx(float(sealed.call("_hammer_embed_fraction_at", 2.4)), 1.0))
		if DisplayServer.get_name() == "headless":
			print("FRM_BOTTLE_HAMMER_PREVIEW_SKIPPED headless display driver")
		else:
			await get_tree().process_frame
			var hammer_frame_before := get_viewport().get_texture().get_image()
			await get_tree().create_timer(0.35).timeout
			var hammer_frame_after := get_viewport().get_texture().get_image()
			var hammer_capture_dir := ProjectSettings.globalize_path(SEALED_CAPTURE_DIRECTORY)
			var hammer_capture_created := DirAccess.make_dir_recursive_absolute(hammer_capture_dir)
			var hammer_capture_path := hammer_capture_dir.path_join("sealed-hammer-setup.png")
			var hammer_capture_saved := ((hammer_capture_created == OK or hammer_capture_created == ERR_ALREADY_EXISTS)
				and hammer_frame_after != null and hammer_frame_after.save_png(hammer_capture_path) == OK)
			var hammer_motion_pixels := _count_changed_pixels_in_region(hammer_frame_before, hammer_frame_after, Rect2i(55, 105, 250, 175))
			_check("hammer test has a rendered still-sealed setup and visible impact motion",
				hammer_capture_saved and hammer_frame_after.get_size() == CAPTURE_SIZE and hammer_motion_pixels > 0)
			print("FRM_BOTTLE_HAMMER_PREVIEW path=", hammer_capture_path, " changed_pixels=", hammer_motion_pixels)
			await get_tree().create_timer(2.1).timeout
			var final_hammer_frame := get_viewport().get_texture().get_image()
			var final_hammer_path := hammer_capture_dir.path_join("sealed-hammer-final.png")
			var final_hammer_saved := final_hammer_frame != null and final_hammer_frame.save_png(final_hammer_path) == OK
			_check("final rendered blow leaves the bottle partly behind intact brick",
				final_hammer_saved and _count_changed_pixels_in_region(hammer_frame_after, final_hammer_frame,
					Rect2i(110, 179, 120, 100)) > 0)
		sealed.get_node("Next").emit_signal("pressed")
		_check("CH0012 ends with the still-sealed bottle stowed", sealed.get("_beat") == 3 and sealed.get_node("Story").text.contains("依旧打不开"))
		sealed.get_node("Next").emit_signal("pressed")
		_check("normal completion emits once and no checkpoint", outcomes == ["completed"] and checkpoints.is_empty())
		_check("completion stops local sound", not sealed.get_node("ProceduralScore").playing)
		sealed.cleanup_stage()
		sealed.queue_free()
		await get_tree().process_frame

	var a01_asset_root := OS.get_environment(A01_RUNNER_ROOT_ENV).strip_edges()
	if a01_asset_root.is_empty():
		a01_asset_root = ProjectSettings.globalize_path(A01_ASSET_ROOT)
	OS.set_environment(A01_TRIAL_FLAG, "0")
	OS.set_environment(A01_TRIAL_ROOT, a01_asset_root)
	var disabled_a01 := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
	if disabled_a01 != null:
		_check("the A01 visual trial is explicitly default-off and preserves the existing Stage composition",
			not bool(disabled_a01.get("_a01_trial_active"))
			and (disabled_a01.get_node("CaptionBackplate") as Panel).position == Vector2(320, 78)
			and (disabled_a01.get_node("CaptionBackplate") as Panel).size == Vector2(300, 216))
		disabled_a01.cleanup_stage()
		disabled_a01.queue_free()
		await get_tree().process_frame

	OS.set_environment(A01_TRIAL_FLAG, "1")
	OS.set_environment(A01_TRIAL_ROOT, a01_asset_root.path_join("missing-a01-assets"))
	var missing_a01 := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
	if missing_a01 != null:
		_check("a missing A01 asset root rejects the complete set and leaves the legacy Stage active",
			not bool(missing_a01.get("_a01_trial_active"))
			and missing_a01.get("_a01_night_indoor") == null
			and missing_a01.get("_a01_night_outdoor") == null
			and missing_a01.get("_a01_closed_bottle") == null
			and missing_a01.get("_a01_open_body") == null
			and missing_a01.get("_a01_open_cap") == null)
		missing_a01.cleanup_stage()
		missing_a01.queue_free()
		await get_tree().process_frame

	var a01_script := load("res://scripts/nps/stages/frm_mysterious_bottle_performance.gd") as Script
	var a01_asset_definitions: Dictionary = a01_script.get("A01_TRIAL_ASSETS")
	var a01_preflight := _preflight_a01_assets(a01_asset_root, a01_asset_definitions)
	var a01_missing: Array[String] = a01_preflight.get("missing", [])
	var a01_invalid: Array[String] = a01_preflight.get("invalid", [])
	var a01_assets_verified := a01_missing.is_empty() and a01_invalid.is_empty()
	if not a01_invalid.is_empty():
		_check("present A01 private sidecars pass every SHA, size and decode pin", false)
		push_error("FRM_BOTTLE_A01_ASSETS_INVALID assets=" + ",".join(a01_invalid))
	elif not a01_missing.is_empty():
		print("FRM_BOTTLE_A01_ASSETS_NOT_VERIFIED reason=private_sidecar_missing count=%d assets=%s" % [a01_missing.size(), ",".join(a01_missing)])
	else:
		_check("all private A01 sidecars pass their SHA, size and decode pins", true)

	var bad_sha_root := ProjectSettings.globalize_path("user://r2r-eu02-a01-trial/bad-sha-root-%d" % Time.get_ticks_usec())
	var first_a01_asset: Dictionary = a01_asset_definitions.get("night_indoor", {})
	var bad_sha_relative_path := str(first_a01_asset.get("path", ""))
	var bad_sha_path := bad_sha_root.path_join(bad_sha_relative_path)
	var bad_sha_fixture_paths: Array[String] = []
	var bad_sha_fixture_ready := a01_assets_verified
	if a01_assets_verified:
		for asset_key: String in a01_asset_definitions:
			var definition: Dictionary = a01_asset_definitions[asset_key]
			var relative_path := str(definition.get("path", ""))
			var destination := bad_sha_root.path_join(relative_path)
			var directory_error := DirAccess.make_dir_recursive_absolute(destination.get_base_dir())
			if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
				bad_sha_fixture_ready = false
				continue
			bad_sha_fixture_paths.append(destination)
			var output := FileAccess.open(destination, FileAccess.WRITE)
			if output == null:
				bad_sha_fixture_ready = false
				continue
			if asset_key == "night_indoor":
				output.store_string("invalid A01 sidecar fixture: hash must not match")
			else:
				var source_path := a01_asset_root.path_join(relative_path)
				var source_bytes := FileAccess.get_file_as_bytes(source_path)
				if source_bytes.is_empty():
					bad_sha_fixture_ready = false
				else:
					output.store_buffer(source_bytes)
			output.close()
		var copied_paths: Array[String] = []
		for fixture_path: String in bad_sha_fixture_paths:
			if FileAccess.file_exists(fixture_path):
				copied_paths.append(fixture_path)
		if copied_paths.size() != a01_asset_definitions.size():
			bad_sha_fixture_ready = false
		var bad_sha_preflight := _preflight_a01_assets(bad_sha_root, a01_asset_definitions)
		var bad_sha_missing: Array[String] = bad_sha_preflight.get("missing", [])
		var bad_sha_invalid: Array[String] = bad_sha_preflight.get("invalid", [])
		var only_night_indoor_is_corrupt := bad_sha_missing.is_empty() \
			and bad_sha_invalid.size() == 1 and bad_sha_invalid[0] == "night_indoor:sha"
		_check("wrong-SHA fixture has all five paths and only night_indoor fails its SHA pin",
			bad_sha_fixture_ready and only_night_indoor_is_corrupt)
		if bad_sha_fixture_ready and only_night_indoor_is_corrupt:
			OS.set_environment(A01_TRIAL_ROOT, bad_sha_root)
			OS.set_environment(A01_TRIAL_FLAG, "1")
			var bad_sha_a01 := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
			if bad_sha_a01 != null:
				_check("a present A01 sidecar with an invalid SHA is rejected and falls back atomically",
					not bool(bad_sha_a01.get("_a01_trial_active"))
					and bad_sha_a01.get("_a01_night_indoor") == null
					and bad_sha_a01.get("_a01_night_outdoor") == null
					and bad_sha_a01.get("_a01_closed_bottle") == null
					and bad_sha_a01.get("_a01_open_body") == null
					and bad_sha_a01.get("_a01_open_cap") == null)
				bad_sha_a01.cleanup_stage()
				bad_sha_a01.queue_free()
				await get_tree().process_frame
			else:
				_check("a present wrong-SHA A01 sidecar test Stage could not be created", false)
	else:
		var bad_parent_error := DirAccess.make_dir_recursive_absolute(bad_sha_path.get_base_dir())
		var bad_sha_file: FileAccess = null
		if bad_parent_error == OK or bad_parent_error == ERR_ALREADY_EXISTS:
			bad_sha_file = FileAccess.open(bad_sha_path, FileAccess.WRITE)
		if bad_sha_file != null:
			bad_sha_file.store_string("invalid A01 sidecar fixture: hash must not match")
			bad_sha_file.close()
		var bad_sha_rejected := bad_sha_file != null \
			and FileAccess.file_exists(bad_sha_path) \
			and FileAccess.get_sha256(bad_sha_path).to_lower() != str(first_a01_asset.get("sha256", "")) \
			and FRM_PRIVATE_ART_LOADER.load_png(bad_sha_path,
				str(first_a01_asset.get("sha256", "")), first_a01_asset.get("size", Vector2i.ZERO)) == null
		_check("the private loader rejects this exact wrong-SHA path despite other A01 assets being unavailable", bad_sha_rejected)
		print("FRM_BOTTLE_A01_SHA_NEGATIVE_NOT_VERIFIED reason=complete_valid_sidecar_set_missing missing=%s invalid=%s" % [
			",".join(a01_missing), ",".join(a01_invalid)])
		if FileAccess.file_exists(bad_sha_path):
			DirAccess.remove_absolute(bad_sha_path)
	if not bad_sha_fixture_paths.is_empty():
		for fixture_path: String in bad_sha_fixture_paths:
			if FileAccess.file_exists(fixture_path):
				DirAccess.remove_absolute(fixture_path)

	OS.set_environment(A01_TRIAL_ROOT, a01_asset_root)
	var green := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
	OS.set_environment(A01_TRIAL_FLAG, original_a01_flag)
	if original_a01_root.is_empty():
		OS.unset_environment(A01_TRIAL_ROOT)
	else:
		OS.set_environment(A01_TRIAL_ROOT, original_a01_root)
	if green != null and a01_assets_verified:
		var a01_indoor := green.get("_a01_night_indoor") as Texture2D
		var a01_outdoor := green.get("_a01_night_outdoor") as Texture2D
		var a01_closed := green.get("_a01_closed_bottle") as Texture2D
		var a01_open_body := green.get("_a01_open_body") as Texture2D
		var a01_open_cap := green.get("_a01_open_cap") as Texture2D
		_check("the approved five-layer A01 set activates only with the explicit trial flag and each pinned texture has its contracted canvas",
			bool(green.get("_a01_trial_active"))
			and a01_indoor != null and a01_indoor.get_size() == Vector2(1448, 1086)
			and a01_outdoor != null and a01_outdoor.get_size() == Vector2(1448, 1086)
			and a01_closed != null and a01_closed.get_size() == Vector2(1728, 1344)
			and a01_open_body != null and a01_open_body.get_size() == Vector2(1728, 1344)
			and a01_open_cap != null and a01_open_cap.get_size() == Vector2(1728, 1344))
		var a01_caption := green.get_node("CaptionBackplate") as Panel
		var a01_inspect := green.get_node("InspectBackplate") as Panel
		var a01_story := green.get_node("Story") as Label
		var a01_detail := green.get_node("Detail") as Label
		var a01_inspect_button := green.get_node("Inspect") as Button
		var a01_sound_button := green.get_node("Sound") as Button
		var a01_next := green.get_node("Next") as Button
		var a01_skip_button := green.get_node("Skip") as Button
		var a01_beat_counter := green.get_node("BeatCounter") as Label
		var a01_backdrop_base: Color = green.get_script().get("A01_BACKDROP_BASE_COLOR")
		green.apply_accessibility_preferences(1.0, false)
		print("A01_RUNNER_LAYOUT caption_pos=", a01_caption.position, " caption_size=", a01_caption.size,
			" inspect_pos=", a01_inspect.position, " inspect_size=", a01_inspect.size,
			" story_pos=", a01_story.position, " story_size=", a01_story.size,
			" detail_visible=", a01_detail.visible, " next_pos=", a01_next.position,
			" next_size=", a01_next.size, " beat_counter=", green.get_node("BeatCounter").text)
		_check("A01 follows the signed main-view, bottom caption and shared Inspect panel bounds",
			a01_caption.position == Vector2(26.25, 256.25)
			and a01_caption.size == Vector2(587.5, 53.75)
			and a01_inspect.position == Vector2(30.0, 169.375)
			and a01_inspect.size == Vector2(580.0, 141.875)
			and a01_story.position == Vector2(41.25, 254.75)
			and a01_story.size.x == 552.5 and a01_story.size.y >= 49.0 and a01_story.size.y <= 60.0
			and not a01_detail.visible
			and a01_inspect_button.position == Vector2(27.5, 316.875)
			and a01_inspect_button.size.x == 103.125
			and a01_sound_button.position == Vector2(136.25, 316.875)
			and a01_sound_button.size.x == 110.625
			and a01_next.position == Vector2(393.75, 314.375)
			and a01_next.size.x == 127.5 and a01_next.size.y <= 40.0
			and a01_skip_button.position == Vector2(528.75, 316.875)
			and a01_skip_button.size.x == 85.0
			and a01_next.position.y + a01_next.size.y <= 360.0
			and a01_inspect_button.position.y + a01_inspect_button.size.y <= 360.0
			and a01_sound_button.position.y + a01_sound_button.size.y <= 360.0
			and a01_skip_button.position.y + a01_skip_button.size.y <= 360.0
			and a01_beat_counter.position == Vector2(548, 10)
			and a01_beat_counter.size == Vector2(80, 24)
			and a01_beat_counter.autowrap_mode == TextServer.AUTOWRAP_OFF
			and a01_beat_counter.text == "01/04"
			and a01_backdrop_base.a == 1.0
			and green.size == Vector2(640, 360))
		_check("A01 bottle layers share the contract canvas and keep the green cue at the inspected mouth anchor",
			green.get_script().get("A01_BOTTLE_ORIGIN") == Vector2(187.5, 56.25)
			and is_equal_approx(float(green.get_script().get("A01_BOTTLE_SCALE")), 0.146875)
			and green.get_script().get("A01_BOTTLE_MOUTH_ANCHOR") == Vector2(849.5, 324.0)
			and a01_open_body.get_size() == a01_open_cap.get_size())
		var cues: Array[String] = []
		var outcomes: Array[String] = []
		var checkpoints: Array[String] = []
		green.cue_reached.connect(func(cue_id: String, _token: String) -> void: cues.append(cue_id))
		green.presentation_finished.connect(func(outcome: String, _token: String) -> void: outcomes.append(outcome))
		green.interaction_requested.connect(func(checkpoint_id: String, _value: String, _token: String) -> void: checkpoints.append(checkpoint_id))
		var late_backplate := green.get_node("CaptionBackplate") as Panel
		var inspect_backplate := green.get_node("InspectBackplate") as Panel
		green.apply_accessibility_preferences(1.0, false)
		await get_tree().process_frame
		_check("A01 keeps its bottom caption card visible in normal mode",
			late_backplate.visible and not inspect_backplate.visible
			and late_backplate.position == Vector2(26.25, 256.25)
			and late_backplate.size == Vector2(587.5, 53.75))
		green.apply_accessibility_preferences(1.4, true)
		await get_tree().process_frame
		var backplate_style := late_backplate.get_theme_stylebox("panel") as StyleBoxFlat
		_check("A01 high contrast retains a black-white reading card and uses its signed bounds",
			late_backplate.visible and not inspect_backplate.visible
			and late_backplate.mouse_filter == Control.MOUSE_FILTER_IGNORE
			and backplate_style != null and backplate_style.bg_color == Color.BLACK
			and backplate_style.border_color == Color.WHITE
			and backplate_style.get_border_width(SIDE_LEFT) == 2
			and backplate_style.get_border_width(SIDE_RIGHT) == 2)
		_check("A01 140% high-contrast progress stays on one complete line inside the viewport",
			_a01_counter_fits(green))
		green.apply_accessibility_preferences(original_text_scale, original_high_contrast)
		green.play_stage()
		_check("night performance begins at first white light", cues == ["frm_bottle_ch0013_first_white_light"])
		_check("first night preserves cold sensation and skylight source", green.get_node("Story").text.contains("天窗") and green.get_node("Story").text.contains("冰凉"))
		_check("the indoor observation starts at night one", int(green.call("_night_mark_count_at", "night_indoor", 0.0)) == 1)
		green.apply_accessibility_preferences(1.4, false)
		await get_tree().process_frame
		_check("A01 140% bottom caption keeps the full current story inside its panel",
			_a01_caption_fits(green))
		green.get_node("Inspect").emit_signal("pressed")
		await get_tree().process_frame
		_check_a01_inspection_fits(green, "first white-light cue")
		green.get_node("Inspect").emit_signal("pressed")
		green.apply_accessibility_preferences(original_text_scale, original_high_contrast)
		_check("the open-air shot transition progresses smoothly from roof to moonlit ridge",
			is_zero_approx(float(green.call("_night_environment_transition_fraction_at", 0.0)))
			and is_equal_approx(float(green.call("_night_environment_transition_fraction_at", 0.36)), 0.5)
			and is_equal_approx(float(green.call("_night_environment_transition_fraction_at", 0.72)), 1.0))
		var indoor_transition_frame: Image = null
		if DisplayServer.get_name() != "headless":
			green.set("_motion_time", 0.0)
			green.queue_redraw()
			await get_tree().process_frame
			indoor_transition_frame = get_viewport().get_texture().get_image()
		for _frame in range(3):
			await get_tree().process_frame
		var motion_before_pause: float = green.get("_motion_time")
		_check("night light strands animate locally", motion_before_pause > 0.0)
		green.pause_stage()
		await get_tree().process_frame
		_check("night motion pauses with the Stage", is_equal_approx(green.get("_motion_time"), motion_before_pause))
		green.resume_stage()
		green.get_node("Next").emit_signal("pressed")
		_check("open-air view carries a larger light cluster, not a new effect", green.get("_beat") == 1 and green.get_node("Story").text.contains("更大的光团"))
		green.apply_accessibility_preferences(1.4, false)
		await get_tree().process_frame
		_check("A01 140% open-air caption keeps the full current story inside its panel", _a01_caption_fits(green))
		green.get_node("Inspect").emit_signal("pressed")
		await get_tree().process_frame
		_check_a01_inspection_fits(green, "open-air cue")
		green.get_node("Inspect").emit_signal("pressed")
		green.apply_accessibility_preferences(original_text_scale, original_high_contrast)
		var bounce_before_second_night: float = green.call("_night_ground_bounce_strength", 0.69)
		var bounce_during_second_night: float = green.call("_night_ground_bounce_strength", 0.95)
		var bounce_during_third_night: float = green.call("_night_ground_bounce_strength", 1.65)
		var bounce_after_third_night: float = green.call("_night_ground_bounce_strength", 2.2)
		_check("outdoor ground bounce waits for night two", is_zero_approx(bounce_before_second_night))
		_check("outdoor ground bounce grows across nights two and three",
			bounce_during_second_night > 0.0 and bounce_during_third_night > bounce_during_second_night
			and bounce_after_third_night > bounce_during_third_night and bounce_after_third_night <= 0.1601)
		if DisplayServer.get_name() == "headless":
			print("FRM_BOTTLE_NIGHT_TRANSITION_PREVIEW_SKIPPED headless display driver")
		else:
			await get_tree().create_timer(0.36).timeout
			var transition_frame := get_viewport().get_texture().get_image()
			await get_tree().create_timer(0.45).timeout
			var open_air_frame := get_viewport().get_texture().get_image()
			var capture_directory := ProjectSettings.globalize_path(CAPTURE_DIRECTORY)
			var capture_created := DirAccess.make_dir_recursive_absolute(capture_directory)
			var captures_saved := (capture_created == OK or capture_created == ERR_ALREADY_EXISTS)
			if captures_saved:
				captures_saved = indoor_transition_frame != null and transition_frame != null and open_air_frame != null \
					and indoor_transition_frame.save_png(capture_directory.path_join("night-skylight-before.png")) == OK \
					and transition_frame.save_png(capture_directory.path_join("night-skylight-to-open-air.png")) == OK \
					and open_air_frame.save_png(capture_directory.path_join("night-open-air-settled.png")) == OK
			var transition_region := Rect2i(126, 0, 388, 291)
			await get_tree().create_timer(1.4).timeout
			var bounce_frame := get_viewport().get_texture().get_image()
			captures_saved = captures_saved and bounce_frame != null \
				and bounce_frame.save_png(capture_directory.path_join("night-open-air-late-night-bounce.png")) == OK
			var indoor_to_transition_pixels := _count_changed_pixels_in_region(indoor_transition_frame, transition_frame, transition_region)
			var transition_to_open_air_pixels := _count_changed_pixels_in_region(transition_frame, open_air_frame, transition_region)
			_check("rendered transition visibly replaces the skylight room with the open-air ridge", captures_saved
				and indoor_to_transition_pixels > 40 and transition_to_open_air_pixels > 40)
			print("FRM_BOTTLE_NIGHT_TRANSITION_PREVIEW dir=", capture_directory,
				" indoor_to_transition_pixels=", indoor_to_transition_pixels,
				" transition_to_open_air_pixels=", transition_to_open_air_pixels)
		_check("open-air light and eight-night markers build progressively",
			int(green.call("_night_mark_count_at", "night_outdoor", 0.0)) == 1
			and int(green.call("_night_mark_count_at", "night_outdoor", 4.9)) == 8
			and int(green.call("_night_light_stream_count", false, 0.0))
			< int(green.call("_night_light_stream_count", false, 4.9)))
		green.get_node("Next").emit_signal("pressed")
		_check("eighth-day signs complete the eight-night visual timeline but remain unread",
			green.get("_beat") == 2 and green.get_node("Story").text.contains("陌生金色字形")
			and green.get_node("Detail").text.is_empty()
			and int(green.call("_night_mark_count_at", "unknown_glyphs", 0.0)) == 8)
		green.apply_accessibility_preferences(1.4, false)
		await get_tree().process_frame
		_check("A01 140% eighth-day caption keeps the full current story inside its panel", _a01_caption_fits(green))
		var unreadable_glyph_frame: Image = null
		if DisplayServer.get_name() != "headless":
			await get_tree().create_timer(0.42).timeout
			unreadable_glyph_frame = get_viewport().get_texture().get_image()
		green.get_node("Inspect").emit_signal("pressed")
		_check("unknown symbols are not transcribed", green.get_node("Detail").text.contains("辨認") or green.get_node("Detail").text.contains("辨认"))
		green.apply_accessibility_preferences(1.4, false)
		await get_tree().process_frame
		_check_a01_inspection_fits(green, "eighth-day signs cue")
		green.apply_accessibility_preferences(original_text_scale, original_high_contrast)
		green.get_node("Next").emit_signal("pressed")
		_check("the final cue retains the sourced drop text while the opaque mouth never draws a solid drop",
			green.get("_beat") == 3 and green.get_node("Story").text.contains("一滴")
			and green.get_node("Story").text.contains("用途未知")
			and not green.has_method("_draw_green_drop") and green.has_method("_draw_green_mouth_glow"))
		green.apply_accessibility_preferences(1.4, false)
		await get_tree().process_frame
		_check("A01 140% green-liquid caption keeps the full current story inside its panel", _a01_caption_fits(green))
		var expected_night_cues: Array[String] = [
			"frm_bottle_ch0013_first_white_light", "frm_bottle_ch0013_open_air",
			"frm_bottle_ch0014_eighth_day_signs", "frm_bottle_ch0014_green_liquid_seen"]
		var actual_night_cues: Array[String] = []
		for cue_id in cues:
			if cue_id in expected_night_cues:
				actual_night_cues.append(cue_id)
		_check("normal CH0013-14 beat cues retain the authored indoor-to-drop order",
			actual_night_cues == expected_night_cues)
		_check("the original cap and one-shot reveal cue timings remain unchanged while the mouth glow is brief",
			is_zero_approx(float(green.call("_bottle_cap_open_fraction_at", 0.0)))
			and is_equal_approx(float(green.call("_bottle_cap_open_fraction_at", 0.5)), 1.0)
			and is_zero_approx(float(green.call("_green_drop_reveal_fraction_at", 0.5)))
			and float(green.call("_green_drop_reveal_fraction_at", 0.86)) > 0.0
			and float(green.call("_green_drop_reveal_fraction_at", 0.86)) < 1.0
			and is_equal_approx(float(green.call("_green_drop_reveal_fraction_at", 1.22)), 1.0)
			and is_zero_approx(float(green.call("_green_mouth_glow_alpha_at", 0.5)))
			and float(green.call("_green_mouth_glow_alpha_at", 0.68)) > 0.9
			and float(green.call("_green_mouth_glow_alpha_at", 0.85)) > 0.0
			and is_zero_approx(float(green.call("_green_mouth_glow_alpha_at", 0.9))))
		_check("the eight-night marker remains secondary and fades only within the final visual cue",
			is_equal_approx(float(green.call("_night_timeline_alpha_at", "night_outdoor", 0.9)), 1.0)
			and float(green.call("_night_timeline_alpha_at", "opened_green_drop", 0.9)) < 1.0
			and is_equal_approx(float(green.call("_night_timeline_alpha_at", "opened_green_drop", 1.22)), 0.38))
		var cap_closed: Rect2 = green.call("_bottle_cap_rect_at", 0.0)
		var cap_midpoint: Rect2 = green.call("_bottle_cap_rect_at", 0.25)
		var cap_rest: Rect2 = green.call("_bottle_cap_rect_at", 0.5)
		_check("the native cap starts seated, moves continuously, and settles at the bottle's lower-right ground line",
			cap_closed == Rect2(151.0, 106.0, 26.0, 23.0)
			and cap_midpoint.position.is_equal_approx(cap_closed.position.lerp(cap_rest.position, 0.5))
			and cap_rest.position.x > 164.0 + 48.0
			and is_equal_approx(cap_rest.end.y, 255.0)
			and cap_rest.position.x > 169.0 + 18.0
			and cap_rest.end.x < 305.0)
		var a01_cap_bounds := a01_open_cap.get_image().get_used_rect()
		var a01_cap_offset: Vector2 = green.call("_a01_cap_offset_at", 0.5)
		var a01_cap_rect := Rect2(
			Vector2(green.get_script().get("A01_BOTTLE_ORIGIN")) + a01_cap_offset / 1.6,
			Vector2(1728, 1344) * float(green.get_script().get("A01_BOTTLE_SCALE")))
		_check("A01 cap retains its same-canvas alpha bounds and signed 0.5-second rest offset",
			a01_cap_bounds.size.x > 0 and a01_cap_bounds.size.y > 0
			and a01_cap_rect.position == Vector2(295.0, 181.875)
			and a01_cap_rect.size.is_equal_approx(Vector2(253.8, 197.4)))
		if DisplayServer.get_name() == "headless":
			print("FRM_BOTTLE_CH0014_REVEAL_PREVIEW_SKIPPED headless display driver")
		else:
			await get_tree().create_timer(0.55).timeout
			var cap_open_frame := get_viewport().get_texture().get_image()
			var cap_progress := float(green.call("_bottle_cap_open_fraction_at", green.get("_motion_time")))
			var drop_before_cap := float(green.call("_green_drop_reveal_fraction_at", green.get("_motion_time")))
			var glow_before_cap := float(green.call("_green_mouth_glow_alpha_at", green.get("_motion_time")))
			await get_tree().create_timer(0.30).timeout
			var first_glow_frame := get_viewport().get_texture().get_image()
			var first_glow_progress := float(green.call("_green_mouth_glow_alpha_at", green.get("_motion_time")))
			await get_tree().create_timer(0.50).timeout
			var settled_glow_frame := get_viewport().get_texture().get_image()
			var settled_glow_progress := float(green.call("_green_mouth_glow_alpha_at", green.get("_motion_time")))
			var capture_directory := ProjectSettings.globalize_path(CAPTURE_DIRECTORY)
			var capture_created := DirAccess.make_dir_recursive_absolute(capture_directory)
			var captures_saved := (capture_created == OK or capture_created == ERR_ALREADY_EXISTS)
			if captures_saved:
				captures_saved = unreadable_glyph_frame != null and cap_open_frame != null and first_glow_frame != null and settled_glow_frame != null \
					and unreadable_glyph_frame.save_png(capture_directory.path_join("ch0014-unreadable-glyphs.png")) == OK \
					and cap_open_frame.save_png(capture_directory.path_join("ch0014-cap-open-before-mouth-glow.png")) == OK \
					and first_glow_frame.save_png(capture_directory.path_join("ch0014-brief-mouth-glow.png")) == OK \
					and settled_glow_frame.save_png(capture_directory.path_join("ch0014-after-mouth-glow.png")) == OK
			var glyph_to_open_pixels := _count_changed_pixels_in_region(unreadable_glyph_frame, cap_open_frame, Rect2i(255, 60, 160, 175))
			var open_to_glow_pixels := _count_changed_pixels_in_region(cap_open_frame, first_glow_frame, Rect2i(305, 110, 34, 34))
			var glow_to_settled_pixels := _count_changed_pixels_in_region(first_glow_frame, settled_glow_frame, Rect2i(305, 110, 34, 34))
			_check("rendered CH0014 opens the cap before a brief mouth glow and then clears it without a solid drop", captures_saved
				and cap_progress >= 0.99 and drop_before_cap <= 0.05 and glow_before_cap <= 0.001
				and first_glow_progress > 0.0 and first_glow_progress < 1.0 and settled_glow_progress <= 0.001
				and glyph_to_open_pixels > 40 and open_to_glow_pixels > 0 and glow_to_settled_pixels > 0)
			print("FRM_BOTTLE_CH0014_REVEAL_PREVIEW dir=", capture_directory,
				" cap=", cap_progress, " drop_cue_progress=", drop_before_cap,
				" glow_before=", glow_before_cap, " first_glow=", first_glow_progress, " settled_glow=", settled_glow_progress,
				" glyph_to_open_pixels=", glyph_to_open_pixels,
				" open_to_glow_pixels=", open_to_glow_pixels,
				" glow_to_settled_pixels=", glow_to_settled_pixels)
		for _frame in range(3):
			await get_tree().process_frame
		var reveal_motion: float = green.get("_motion_time")
		_check("the mouth-glow cue uses the existing reveal Stage clock", reveal_motion > 0.0)
		if DisplayServer.get_name() != "headless":
			var finished_caption_tween := green.get("_beat_transition") as Tween
			_check("caption tween is complete by the time the drop is fully revealed",
				finished_caption_tween != null and not finished_caption_tween.is_valid())
		green.pause_stage()
		await get_tree().process_frame
		_check("mouth-glow reveal timing pauses with the Stage", is_equal_approx(green.get("_motion_time"), reveal_motion))
		green.resume_stage()
		_check("pause and resume remain safe after caption animation has finished", green.state == "playing")
		green.get_node("Inspect").emit_signal("pressed")
		_check("liquid inspection states it is not tested", green.get_node("Detail").text.contains("没有试用"))
		green.apply_accessibility_preferences(1.4, false)
		await get_tree().process_frame
		_check_a01_inspection_fits(green, "green-liquid cue")
		green.apply_accessibility_preferences(1.4, true)
		await get_tree().process_frame
		_check("A01 140% high contrast keeps both full cue texts inside the Inspect card",
			(green.get_node("Story") as Label).get_theme_color("font_color") == Color.WHITE
			and (green.get_node("Detail") as Label).get_theme_color("font_color") == Color.WHITE
			and (green.get_node("InspectBackplate") as Panel).visible
			and ((green.get_node("InspectBackplate") as Panel).get_theme_stylebox("panel") as StyleBoxFlat).bg_color == Color.BLACK)
		_check_a01_inspection_fits(green, "green-liquid cue, high contrast")
		green.apply_accessibility_preferences(original_text_scale, original_high_contrast)
		await _capture_green_mouth_glow_frames(green)
		_check("no stage cue requests a Host checkpoint or reward", checkpoints.is_empty() and outcomes.is_empty())
		green.get_node("Skip").emit_signal("pressed")
		_check("player skip emits a skipped presentation only", outcomes == ["skipped"] and checkpoints.is_empty())
		_check("skip stops music and does not imply discovery reward", not green.get_node("ProceduralScore").playing)
		green.cleanup_stage()
		green.queue_free()
		await get_tree().process_frame
	elif green != null:
		_check("unavailable A01 private sidecars leave the complete legacy Stage fallback active",
			not bool(green.get("_a01_trial_active"))
			and green.get("_a01_night_indoor") == null
			and green.get("_a01_night_outdoor") == null
			and green.get("_a01_closed_bottle") == null
			and green.get("_a01_open_body") == null
			and green.get("_a01_open_cap") == null
			and (green.get_node("CaptionBackplate") as Panel).position == Vector2(320, 78)
			and (green.get_node("CaptionBackplate") as Panel).size == Vector2(300, 216))
		green.cleanup_stage()
		green.queue_free()
		await get_tree().process_frame
	else:
		_check("A01 night Stage could not be created", false)

	var replay := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
	if replay != null:
		replay.play_stage()
		_check("fresh Stage replay starts at first night with no inherited inspection", replay.get("_beat") == 0 and replay.get_node("Detail").text.is_empty() and replay.get_node("Story").text.contains("天窗"))
		replay.abort_stage()
		_check("abort is distinct and does not complete the story", replay.state == "aborted")
		replay.queue_free()
		await get_tree().process_frame

	var fallback := await _make_stage("res://scenes/nps/frm_mysterious_bottle_sealed.tscn", "frm_event_mysterious_bottle_sealed", -1, "res://content/narrative/missing_bottle_cues.json")
	if fallback != null:
		fallback.play_stage()
		_check("missing cue data keeps the authored local fallback readable", fallback.get_node("FallbackStatus").text.contains("本地备援") and fallback.get_node("Story").text.contains("浅绿小瓶"))
		_check("missing cue data leaves local vector and score fallback usable", fallback.get_node("ProceduralScore").stream is AudioStreamWAV and fallback.get_node("Next").text == "下一段")
		fallback.abort_stage()
		fallback.queue_free()
		await get_tree().process_frame

	var silent := await _make_stage("res://scenes/nps/frm_mysterious_bottle_sealed.tscn", "frm_event_mysterious_bottle_sealed", 0)
	if silent != null:
		silent.play_stage()
		_check("unavailable score has visible silent fallback and readable story", silent.get_node("FallbackStatus").text.contains("静音") and silent.get_node("Sound").disabled and not silent.get_node("Next").disabled)
		silent.abort_stage()
		silent.queue_free()
		await get_tree().process_frame

	var mismatched := load("res://scenes/nps/frm_mysterious_bottle_sealed.tscn").instantiate() as NPSStage
	add_child(mismatched)
	var failures: Array[String] = []
	mismatched.stage_failed.connect(func(reason: String, _token: String) -> void: failures.append(reason))
	mismatched.prepare({"event_id": "frm_event_mysterious_bottle_green_liquid", "token": "test:wrong_event"}, null, {})
	_check("wrong event cannot play sealed scene", failures == ["frm_event_mismatch"] and mismatched.state == "detached")
	mismatched.queue_free()
	await get_tree().process_frame

	_finish()


func _run_audio_cue_tests() -> void:
	var previous_flag := OS.get_environment(BOTTLE_CUE_FLAG)
	var previous_root := OS.get_environment(BOTTLE_CUE_ROOT)
	var real_audio_root := ProjectSettings.globalize_path(BOTTLE_CUE_AUDIO_DIR)
	var missing_root := ProjectSettings.globalize_path("user://r2r-bottle-audio-missing-%d" % Time.get_ticks_msec())
	var bad_root := ProjectSettings.globalize_path("user://r2r-bottle-audio-bad-sha-%d" % Time.get_ticks_msec())
	OS.set_environment(BOTTLE_CUE_ROOT, real_audio_root)
	OS.unset_environment(BOTTLE_CUE_FLAG)
	var off := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
	if off != null:
		var off_players: Dictionary = off.get("_bottle_cue_players")
		_check("private bottle SFX are default-off when no explicit internal trial flag is set",
			not bool(off.get("_bottle_cue_audio_enabled")) and off_players.is_empty()
			and off.get_node("ProceduralScore").stream is AudioStreamWAV)
		_advance_to_open_bottle(off)
		off.call("_process", 0.51)
		_check("flag-off path keeps authored open animation and drop beat without loading candidate SFX",
			off.get("_beat") == 3 and bool(off.get("_cap_cue_consumed"))
			and bool(off.get("_drop_cue_consumed")) and off_players.is_empty()
			and off.get_node("ProceduralScore").playing)
		off.abort_stage()
		off.queue_free()
		await get_tree().process_frame

	OS.set_environment(BOTTLE_CUE_FLAG, "1")
	OS.set_environment(BOTTLE_CUE_ROOT, missing_root)
	var missing := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
	if missing != null:
		var missing_players: Dictionary = missing.get("_bottle_cue_players")
		_check("missing sidecar files fail closed to the original procedural score",
			missing_players.is_empty() and not bool(missing.get("_bottle_cue_audio_enabled"))
			and missing.get_node("ProceduralScore").stream is AudioStreamWAV)
		missing.abort_stage()
		missing.queue_free()
		await get_tree().process_frame

	OS.set_environment(BOTTLE_CUE_ROOT, real_audio_root)
	var sealed := await _make_stage("res://scenes/nps/frm_mysterious_bottle_sealed.tscn", "frm_event_mysterious_bottle_sealed")
	if sealed != null:
		var sealed_players: Dictionary = sealed.get("_bottle_cue_players")
		_check("night cue audio is unavailable to the earlier sealed-bottle event",
			sealed_players.is_empty() and not bool(sealed.get("_bottle_cue_audio_enabled")))
		sealed.abort_stage()
		sealed.queue_free()
		await get_tree().process_frame

	OS.set_environment(BOTTLE_CUE_ROOT, bad_root)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(bad_root)
	var bad_cap_path := bad_root.path_join("eu02_cap_soft_release_042s_v01.wav")
	var bad_cap := FileAccess.open(bad_cap_path, FileAccess.WRITE)
	if bad_cap != null:
		bad_cap.store_buffer(PackedByteArray([0x52, 0x49, 0x46, 0x46, 0x00, 0x00, 0x00, 0x00]))
		bad_cap.close()
	var valid_drop_source := ProjectSettings.globalize_path(BOTTLE_CUE_AUDIO_DIR.path_join("eu02_single_drop_reveal_072s_v01.wav"))
	var valid_drop_source_file := FileAccess.open(valid_drop_source, FileAccess.READ)
	var valid_drop_bytes := valid_drop_source_file.get_buffer(valid_drop_source_file.get_length()) if valid_drop_source_file != null else PackedByteArray()
	var valid_drop_target := bad_root.path_join("eu02_single_drop_reveal_072s_v01.wav")
	var valid_drop_target_file := FileAccess.open(valid_drop_target, FileAccess.WRITE)
	if valid_drop_target_file != null:
		valid_drop_target_file.store_buffer(valid_drop_bytes)
		valid_drop_target_file.close()
	_check("bad-hash fixture contains one corrupted cue and one verified untouched cue",
		(mkdir_error == OK or mkdir_error == ERR_ALREADY_EXISTS)
		and bad_cap != null and not valid_drop_bytes.is_empty()
		and valid_drop_target_file != null)
	var corrupt := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
	if corrupt != null:
		var corrupt_players: Dictionary = corrupt.get("_bottle_cue_players")
		_check("a corrupted cap SHA is rejected independently while the exact drop WAV remains usable",
			not corrupt_players.has("cap") and corrupt_players.has("drop")
			and bool(corrupt.get("_bottle_cue_audio_enabled")))
		_advance_to_open_bottle(corrupt)
		_check("rejected cap candidate never plays at the opening transition",
			bool(corrupt.get("_cap_cue_consumed")) and not corrupt_players.has("cap"))
		corrupt.call("_process", 0.51)
		var accepted_drop := corrupt_players.get("drop") as AudioStreamPlayer
		_check("verified drop plays once at the first 0.5-second opening-clock crossing",
			bool(corrupt.get("_drop_cue_consumed")) and accepted_drop != null and accepted_drop.playing)
		corrupt.call("_process", 0.6)
		_check("later opening-clock updates do not retrigger the one-shot drop cue",
			bool(corrupt.get("_drop_cue_consumed")) and accepted_drop.playing)
		corrupt.abort_stage()
		corrupt.queue_free()
		await get_tree().process_frame

	OS.set_environment(BOTTLE_CUE_ROOT, real_audio_root)
	var opened := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
	if opened != null:
		var players: Dictionary = opened.get("_bottle_cue_players")
		var cap_player := players.get("cap") as AudioStreamPlayer
		var drop_player := players.get("drop") as AudioStreamPlayer
		var cap_stream := cap_player.stream as AudioStreamWAV if cap_player != null else null
		var drop_stream := drop_player.stream as AudioStreamWAV if drop_player != null else null
		_check("both actual candidates pass their pinned SHA and PCM16 mono 48 kHz stream checks",
			bool(opened.get("_bottle_cue_audio_enabled")) and cap_stream != null and drop_stream != null
			and cap_stream.mix_rate == 48000 and drop_stream.mix_rate == 48000
			and not cap_stream.stereo and not drop_stream.stereo
			and cap_stream.format == AudioStreamWAV.FORMAT_16_BITS and drop_stream.format == AudioStreamWAV.FORMAT_16_BITS
			and cap_stream.data.size() == 40320 and drop_stream.data.size() == 69120
			and cap_stream.loop_mode == AudioStreamWAV.LOOP_DISABLED and drop_stream.loop_mode == AudioStreamWAV.LOOP_DISABLED
			and cap_player.bus == "SFX" and drop_player.bus == "SFX")
		_advance_to_open_bottle(opened)
		_check("cap one-shot starts only on entry to the actual opened-green-drop beat at t=0",
			bool(opened.get("_cap_cue_consumed")) and cap_player.playing
			and not cap_player.stream_paused and not drop_player.playing
			and float(opened.get("_motion_time")) == 0.0)
		opened.pause_stage()
		var paused_motion := float(opened.get("_motion_time"))
		opened.call("_process", 0.51)
		_check("pause freezes the cue clock, pauses the cap sample, and leaves the drop pending",
			opened.state == "paused" and cap_player.stream_paused
			and is_equal_approx(float(opened.get("_motion_time")), paused_motion)
			and not bool(opened.get("_drop_cue_consumed")) and not drop_player.playing)
		opened.resume_stage()
		_check("resume continues the same cap sample without restarting it",
			opened.state == "playing" and cap_player.playing and not cap_player.stream_paused
			and bool(opened.get("_cap_cue_consumed")))
		opened.call("_process", 0.51)
		_check("drop starts at the first playing-time crossing of 0.5 seconds, not with cap",
			bool(opened.get("_drop_cue_consumed")) and drop_player.playing and not drop_player.stream_paused)
		opened.call("_toggle_sound")
		_check("the existing sound toggle mutes the score and stops active one-shot tails",
			not bool(opened.get("_sound_enabled")) and opened.get_node("ProceduralScore").stream_paused
			and not cap_player.playing and not drop_player.playing and opened.get_node("Sound").text == "声音：静音")
		opened.call("_toggle_sound")
		_check("sound-on cannot replay either expired one-shot trigger",
			bool(opened.get("_sound_enabled")) and not cap_player.playing and not drop_player.playing
			and bool(opened.get("_cap_cue_consumed")) and bool(opened.get("_drop_cue_consumed")))
		opened.call("_process", 0.6)
		_check("repeated draw/process time after the cue cannot schedule a second drop",
			bool(opened.get("_drop_cue_consumed")) and not drop_player.playing)
		opened.skip_stage()
		_check("Skip stops active cap/drop tails and cancels later pending cues",
			not cap_player.playing and not drop_player.playing and bool(opened.get("_drop_cue_cancelled")))
		opened.call("_process", 1.0)
		_check("Skip cannot backfill a pending drop cue", not drop_player.playing)
		opened.cleanup_stage()
		opened.queue_free()
		await get_tree().process_frame

	OS.set_environment(BOTTLE_CUE_ROOT, real_audio_root)
	var muted_cap := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
	if muted_cap != null:
		var muted_players: Dictionary = muted_cap.get("_bottle_cue_players")
		var muted_cap_player := muted_players.get("cap") as AudioStreamPlayer
		var muted_drop_player := muted_players.get("drop") as AudioStreamPlayer
		_advance_to_open_bottle(muted_cap)
		muted_cap.call("_toggle_sound")
		_check("muting an active cap cue stops its tail while preserving its consumed trigger",
			muted_cap_player != null and bool(muted_cap.get("_cap_cue_consumed"))
			and not muted_cap_player.playing and not muted_cap_player.stream_paused)
		muted_cap.pause_stage()
		muted_cap.resume_stage()
		_check("Stage pause/resume after user mute cannot restart the stopped cap cue",
			muted_cap.state == "playing" and not muted_cap_player.playing
			and bool(muted_cap.get("_cap_cue_consumed")) and not bool(muted_cap.get("_sound_enabled")))
		muted_cap.call("_process", 0.51)
		_check("the drop crossing during mute is consumed silently rather than queued",
			bool(muted_cap.get("_drop_cue_consumed")) and muted_drop_player != null and not muted_drop_player.playing)
		muted_cap.call("_toggle_sound")
		_check("unmuting after both cue times have passed does not backfill cap or drop audio",
			bool(muted_cap.get("_sound_enabled")) and not muted_cap_player.playing and not muted_drop_player.playing)
		muted_cap.abort_stage()
		muted_cap.queue_free()
		await get_tree().process_frame

	var lifecycle_names := ["finish", "abort", "cleanup"]
	for lifecycle_name: String in lifecycle_names:
		var lifecycle_stage := await _make_stage("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "frm_event_mysterious_bottle_green_liquid")
		if lifecycle_stage == null:
			continue
		var lifecycle_players: Dictionary = lifecycle_stage.get("_bottle_cue_players")
		var lifecycle_cap := lifecycle_players.get("cap") as AudioStreamPlayer
		var lifecycle_drop := lifecycle_players.get("drop") as AudioStreamPlayer
		_advance_to_open_bottle(lifecycle_stage)
		if lifecycle_name != "finish":
			lifecycle_stage.call("_process", 0.51)
		var has_expected_active_tail := lifecycle_cap != null and lifecycle_cap.playing \
			and (lifecycle_name == "finish" or (lifecycle_drop != null and lifecycle_drop.playing))
		if lifecycle_name == "finish":
			lifecycle_stage.finish_stage("completed")
		elif lifecycle_name == "abort":
			lifecycle_stage.abort_stage()
		else:
			lifecycle_stage.cleanup_stage()
		lifecycle_stage.call("_process", 1.0)
		_check("%s stops active cue audio and cancels the still-pending drop" % lifecycle_name,
			has_expected_active_tail and not lifecycle_cap.playing and not lifecycle_drop.playing
			and bool(lifecycle_stage.get("_drop_cue_cancelled")))
		lifecycle_stage.queue_free()
		await get_tree().process_frame

	if previous_flag.is_empty():
		OS.unset_environment(BOTTLE_CUE_FLAG)
	else:
		OS.set_environment(BOTTLE_CUE_FLAG, previous_flag)
	if previous_root.is_empty():
		OS.unset_environment(BOTTLE_CUE_ROOT)
	else:
		OS.set_environment(BOTTLE_CUE_ROOT, previous_root)
	DirAccess.remove_absolute(bad_root.path_join("eu02_cap_soft_release_042s_v01.wav"))
	DirAccess.remove_absolute(bad_root.path_join("eu02_single_drop_reveal_072s_v01.wav"))
	DirAccess.remove_absolute(bad_root)
	_finish()


func _advance_to_open_bottle(stage: NPSStage) -> void:
	stage.play_stage()
	for _beat_index in range(3):
		stage.get_node("Next").emit_signal("pressed")

func _make_stage(path: String, event_id: String, sample_rate: int = -1, cue_path: String = "") -> NPSStage:
	var packed := load(path) as PackedScene
	_check("scene loads: " + path.get_file(), packed != null)
	if packed == null:
		return null
	var stage := packed.instantiate() as NPSStage
	_check("scene uses the shared NPS Stage lifecycle: " + path.get_file(), stage != null)
	if stage == null:
		return null
	if sample_rate >= 0:
		stage.set("motif_sample_rate", sample_rate)
	if not cue_path.is_empty():
		stage.set("cue_data_path", cue_path)
	add_child(stage)
	var failures: Array[String] = []
	stage.stage_failed.connect(func(reason: String, _token: String) -> void: failures.append(reason))
	stage.prepare({"event_id": event_id, "token": "test:%s" % event_id}, null, {})
	await get_tree().process_frame
	_check("stage prepares without Host work: " + event_id, stage.state == "ready" and failures.is_empty())
	return stage

func _preflight_a01_assets(asset_root: String, definitions: Dictionary) -> Dictionary:
	var missing: Array[String] = []
	var invalid: Array[String] = []
	for asset_key: String in definitions:
		var definition: Dictionary = definitions[asset_key]
		var asset_path := asset_root.path_join(str(definition.get("path", "")))
		if not FileAccess.file_exists(asset_path):
			missing.append(asset_key)
			continue
		if FileAccess.get_sha256(asset_path).to_lower() != str(definition.get("sha256", "")):
			invalid.append(asset_key + ":sha")
			continue
		var image := Image.new()
		var image_error := image.load(asset_path)
		var expected_size: Vector2i = definition.get("size", Vector2i.ZERO)
		if image_error != OK or image.get_size() != expected_size:
			invalid.append(asset_key + ":decode_or_size")
	return {"missing": missing, "invalid": invalid}

func _a01_caption_fits(stage: NPSStage) -> bool:
	var story := stage.get_node("Story") as Label
	var backplate := stage.get_node("CaptionBackplate") as Panel
	var font: Font = story.get_theme_font("font")
	var line_height := float(font.get_height(story.get_theme_font_size("font_size")))
	var line_spacing := float(story.get_theme_constant("line_spacing"))
	var line_count := story.get_line_count()
	var content_height := line_height * float(line_count) + line_spacing * float(maxi(line_count - 1, 0))
	var panel_bottom := backplate.position.y + backplate.size.y
	var label_min_bottom := story.position.y + story.get_minimum_size().y
	var reference_physical_scale := 1024.0 / float(CAPTURE_SIZE.x)
	var text_box_bottom_margin_physical := (story.size.y - content_height) * reference_physical_scale
	var panel_content_bottom_margin_physical := (panel_bottom - story.position.y - content_height) * reference_physical_scale
	print("A01_RUNNER_CAPTION lines=", story.get_line_count(), " font_size=", story.get_theme_font_size("font_size"),
		" line_height=", line_height, " line_spacing=", line_spacing, " content_height=", content_height,
		" label_size=", story.size, " min_size=", story.get_minimum_size(),
		" label_min_bottom=", label_min_bottom, " panel_bottom=", panel_bottom,
		" text_box_bottom_margin_physical=", text_box_bottom_margin_physical,
		" panel_content_bottom_margin_physical=", panel_content_bottom_margin_physical)
	return story.visible and story.get_line_count() > 0 and content_height <= story.size.y \
		and story.position.y + content_height <= panel_bottom - 0.5 \
		and story.get_theme_constant("line_spacing") == -4 \
		and label_min_bottom <= panel_bottom and text_box_bottom_margin_physical > 0.0

func _a01_counter_fits(stage: NPSStage) -> bool:
	var counter := stage.get_node("BeatCounter") as Label
	var font: Font = counter.get_theme_font("font")
	var font_size: int = counter.get_theme_font_size("font_size")
	var measured_width := font.get_string_size(counter.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	print("A01_RUNNER_COUNTER text=", counter.text, " font_size=", font_size,
		" measured_width=", measured_width, " label_size=", counter.size,
		" lines=", counter.get_line_count())
	return counter.text == "01/04" and counter.get_line_count() == 1 \
		and counter.autowrap_mode == TextServer.AUTOWRAP_OFF \
		and measured_width <= counter.size.x \
		and counter.position.x >= 0.0 and counter.position.x + counter.size.x <= stage.size.x

func _check_a01_inspection_fits(stage: NPSStage, cue_name: String) -> void:
	var story := stage.get_node("Story") as Label
	var detail := stage.get_node("Detail") as Label
	var backplate := stage.get_node("InspectBackplate") as Panel
	var font: Font = story.get_theme_font("font")
	var detail_font: Font = detail.get_theme_font("font")
	var story_line_height := float(font.get_height(story.get_theme_font_size("font_size")))
	var detail_line_height := float(detail_font.get_height(detail.get_theme_font_size("font_size")))
	var story_content_height := story_line_height * float(story.get_line_count())
	var detail_content_height := detail_line_height * float(detail.get_line_count())
	var panel_bottom := backplate.position.y + backplate.size.y
	var current_beat: Dictionary = stage.call("_current_beat")
	print("A01_RUNNER_INSPECT cue=", cue_name, " story_lines=", story.get_line_count(),
		" story_height=", story_content_height, "/", story.size.y,
		" story_min=", story.get_minimum_size().y, " story_bottom=", story.position.y + story_content_height,
		" detail_lines=", detail.get_line_count(), " detail_height=", detail_content_height, "/", detail.size.y,
		" detail_min=", detail.get_minimum_size().y, " detail_bottom=", detail.position.y + detail_content_height,
		" panel_bottom=", panel_bottom)
	_check("A01 140% Inspect keeps complete " + cue_name + " body and detail inside one card without overlap",
		bool(stage.get("_showing_detail")) and backplate.visible
		and story.visible and detail.visible and not detail.text.is_empty()
		and story.get_theme_constant("line_spacing") != -4
		and story.get_line_count() > 0 and detail.get_line_count() > 0
		and story_content_height <= story.size.y and detail_content_height <= detail.size.y
		and story.get_minimum_size().y <= story.size.y and detail.get_minimum_size().y <= detail.size.y
		and story.position.y + story_content_height <= detail.position.y
		and detail.position.y + detail_content_height <= panel_bottom - 5.0
		and story.position.y >= backplate.position.y and detail.position.y >= backplate.position.y
		and story.text == str(current_beat.get("body", "")))

func _finish() -> void:
	print("FRM_BOTTLE_RESULT passed=", _passed, " failed=", _failures.size())
	get_tree().quit(0 if _failures.is_empty() else 2)


func _capture_green_mouth_glow_frames(stage: Node) -> void:
	if DisplayServer.get_name() == "headless":
		print("FRM_BOTTLE_VISUAL_CAPTURE_SKIPPED headless display driver")
		return
	await get_tree().process_frame
	var first_frame := get_viewport().get_texture().get_image()
	if first_frame == null:
		print("FRM_BOTTLE_VISUAL_CAPTURE_SKIPPED viewport image unavailable")
		return
	await get_tree().create_timer(0.75).timeout
	var second_frame := get_viewport().get_texture().get_image()
	if second_frame == null or second_frame.get_size() != CAPTURE_SIZE:
		print("FRM_BOTTLE_VISUAL_CAPTURE_SKIPPED viewport image size unavailable")
		return
	var directory := ProjectSettings.globalize_path(CAPTURE_DIRECTORY)
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	var frames_saved := false
	if mkdir_result == OK or mkdir_result == ERR_ALREADY_EXISTS:
		frames_saved = first_frame.save_png(directory.path_join("after-glow-a.png")) == OK \
			and second_frame.save_png(directory.path_join("after-glow-b.png")) == OK
	var glow_progress := float(stage.call("_green_mouth_glow_alpha_at", stage.get("_motion_time")))
	_check("the opaque bottle keeps no solid exterior drop after the brief mouth glow",
		frames_saved and glow_progress <= 0.001
		and not stage.has_method("_draw_green_drop"))
	print("FRM_BOTTLE_VISUAL_CAPTURE_DIR ", directory, " after_glow_progress=", glow_progress)


func _count_changed_pixels_in_region(first: Image, second: Image, region: Rect2i) -> int:
	if first == null or second == null or first.get_size() != second.get_size():
		return 0
	var changed := 0
	var end_x := mini(region.end.x, first.get_width())
	var end_y := mini(region.end.y, first.get_height())
	for y in range(maxi(region.position.y, 0), end_y, 2):
		for x in range(maxi(region.position.x, 0), end_x, 2):
			var before := first.get_pixel(x, y)
			var after := second.get_pixel(x, y)
			var difference := absf(before.r - after.r) + absf(before.g - after.g) + absf(before.b - after.b)
			if difference > 0.02:
				changed += 1
	return changed


func _verify_valley_night_visual() -> void:
	campaign = CampaignStateProbe.new()
	campaign.name = "CampaignStateProbe"
	add_child(campaign)
	targets = [{"id": "bottle_night", "position": Vector2(260, 202)}]
	var layers := Node2D.new()
	layers.name = "Layers"
	add_child(layers)
	var scenery := Node2D.new()
	scenery.set_script(load("res://scripts/frm/frm_shenshou_valley_scenery.gd"))
	scenery.set_process(false)
	layers.add_child(scenery)
	await get_tree().process_frame
	scenery.call("_process", 0.0)
	var unavailable_night: Dictionary = scenery.call("_bottle_night_draw_state")
	_check("in-world night lights stay hidden until the sealed bottle is available", unavailable_night.is_empty())
	campaign.sealed_bottle_examined = true
	scenery.call("_process", 0.0)
	var no_night: Dictionary = scenery.call("_bottle_night_draw_state")
	_check("sealed state alone does not show a night that has not happened", no_night.is_empty())
	campaign.bottle_nights_observed = 1
	scenery.call("_process", 0.0)
	var first_night: Dictionary = scenery.call("_bottle_night_draw_state")
	var first_center: Vector2 = first_night.get("center", Vector2.ZERO)
	_check("the first E observation adds one light at the existing authored bottle target",
		first_night.get("nights", 0) == 1 and first_center == Vector2(260, 202)
		and is_zero_approx(float(first_night.get("flight_progress", -1.0))))
	scenery.call("_process", 0.575)
	var half_flight: Dictionary = scenery.call("_bottle_night_draw_state")
	_check("the light motes travel inward briefly after each observation",
		half_flight.get("nights", 0) == 1
		and is_equal_approx(float(half_flight.get("flight_progress", -1.0)), 0.5))
	campaign.bottle_nights_observed = 5
	scenery.call("_process", 0.0)
	var fifth_night: Dictionary = scenery.call("_bottle_night_draw_state")
	_check("later E observations fill their matching night markers without changing progression",
		fifth_night.get("nights", 0) == 5 and campaign.bottle_nights_observed == 5
		and campaign.sealed_bottle_examined and not campaign.green_drop_seen)
	campaign.bottle_nights_observed = 8
	campaign.green_drop_seen = true
	scenery.call("_process", 0.0)
	var completed_night: Dictionary = scenery.call("_bottle_night_draw_state")
	_check("the in-world light motif yields at the eighth-night event for the authored NPS reveal",
		completed_night.is_empty() and campaign.bottle_nights_observed == 8 and campaign.green_drop_seen)
	layers.queue_free()
	campaign.queue_free()
	await get_tree().process_frame
