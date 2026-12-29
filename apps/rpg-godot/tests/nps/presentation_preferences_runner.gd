extends Node
## Actual O02/O06/CH9 Stage regression for presentation preferences and stable cues.

const DEPARTURE_SCENE := "res://scenes/nps/frm_departure_from_home.tscn"
const FORMULA_SCENE := "res://scenes/nps/frm_formula_assessment.tscn"
const FIRST_LAYER_SCENE := "res://scenes/nps/frm_first_layer_recovery.tscn"
const MOTION_SCENE := "res://scenes/nps/motion_stage.tscn"
const VILLAGE_MAP := "frm_map_rural_village"
const VALLEY_MAP := "frm_map_shenshou_valley"

var _passed := 0
var _failed := 0


func _ready() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("PASS ", label)
	else:
		_failed += 1
		push_error("FAIL " + label)


func _run() -> void:
	var previous_preferences: UserPrefs = Globals.user_prefs
	Globals.user_prefs = UserPrefs.new()
	await _check_departure()
	await _check_formula_assessment()
	await _check_first_layer()
	await _check_motion_stage()
	Globals.user_prefs = previous_preferences
	print("NPS_PRESENTATION_PREFERENCES_RESULT passed=", _passed, " failed=", _failed)
	get_tree().quit(0 if _failed == 0 else 2)


func _instantiate_stage(scene_path: String, event_id: String, map_id: String,
		media: Resource = null, checkpoint: Dictionary = {}) -> NPSStage:
	var packed := load(scene_path) as PackedScene
	if packed == null:
		_check(false, event_id + " actual stage scene loads")
		return null
	var stage := packed.instantiate() as NPSStage
	if stage == null:
		_check(false, event_id + " actual scene instantiates as NPSStage")
		return null
	add_child(stage)
	await get_tree().process_frame
	stage.prepare({"event_id": event_id, "map_id": map_id, "token": event_id + ":preferences-test"}, media, {})
	_check(stage.state == "ready", event_id + " accepts its real event/map context")
	if not checkpoint.is_empty():
		stage.restore_presentation_checkpoint(checkpoint)
	return stage


func _release_stage(stage: NPSStage) -> void:
	if stage == null:
		return
	stage.cleanup_stage()
	stage.queue_free()
	await get_tree().process_frame


func _check_departure() -> void:
	var prefs: UserPrefs = Globals.user_prefs
	prefs.reduced_motion = true
	prefs.ui_text_scale = 1.4
	prefs.high_contrast_ui = true
	var technical := load("res://resources/performances/departure-technical.tres") as NPSPerformanceDefinition
	var replacement := load("res://resources/performances/departure-replacement.tres") as NPSPerformanceDefinition
	_check(technical != null and replacement != null and technical.event_id == replacement.event_id
		and technical.media.size() == 1 and replacement.media.size() == 1
		and technical.validation_error().is_empty() and replacement.validation_error().is_empty(),
		"O02 technical and replacement bindings retain one approved Host event")
	if technical == null or replacement == null or technical.media.is_empty() or replacement.media.is_empty():
		return
	var media := technical.media[0] as NPSStageMedia
	var replacement_media := replacement.media[0] as NPSStageMedia
	var neutral_art := load("res://content/narrative/visuals/frm_cinematic_focus.svg") as Texture2D
	_check(media != null and replacement_media != null and neutral_art != null
		and media.texture_role == "paper_overlay" and media.texture == neutral_art
		and replacement_media.texture != media.texture
		and replacement_media.edition_caption != media.edition_caption and replacement_media.accent != media.accent,
		"O02 consumes only the declared neutral paper-overlay texture role")
	if media == null or replacement_media == null or neutral_art == null:
		return
	var fresh := await _instantiate_stage(DEPARTURE_SCENE, "frm_event_departure_from_home", VILLAGE_MAP, media)
	if fresh != null:
		_check((fresh.get_node("TechnicalEdition") as Label).visible
			and fresh.get("_paper_overlay_texture") == neutral_art,
			"O02 displays its edition label and paper overlay on a fresh non-resume entry")
		await _release_stage(fresh)
	var fallback := await _instantiate_stage(DEPARTURE_SCENE, "frm_event_departure_from_home", VILLAGE_MAP)
	if fallback != null:
		_check(not (fallback.get_node("TechnicalEdition") as Label).visible
			and fallback.get("_paper_overlay_texture") == null and fallback.get("_media_accent") == Color.TRANSPARENT,
			"O02 no-media entry keeps the original caption and vector-scene fallback")
		await _release_stage(fallback)
	var no_overlay_media := media.duplicate() as NPSStageMedia
	no_overlay_media.texture_role = "none"
	var no_overlay := await _instantiate_stage(DEPARTURE_SCENE, "frm_event_departure_from_home", VILLAGE_MAP, no_overlay_media)
	if no_overlay != null:
		_check(no_overlay.get("_paper_overlay_texture") == null,
			"O02 ignores the same texture when its declared role is none")
		await _release_stage(no_overlay)
	var unsupported_media := media.duplicate() as NPSStageMedia
	unsupported_media.texture_role = "full_scene"
	var unsupported := await _instantiate_stage(DEPARTURE_SCENE, "frm_event_departure_from_home", VILLAGE_MAP, unsupported_media)
	if unsupported != null:
		_check(unsupported.get("_paper_overlay_texture") == null,
			"O02 rejects an unsupported role that could replace character art")
		await _release_stage(unsupported)
	var start_snapshot := {"version": 1, "event_id": "frm_event_departure_from_home",
		"cue_id": "gathering_firewood", "local_elapsed": 0.6}
	var stage := await _instantiate_stage(DEPARTURE_SCENE, "frm_event_departure_from_home", VILLAGE_MAP,
		media, start_snapshot)
	if stage == null:
		return
	_check(int(stage.get("_beat")) == 1 and is_equal_approx(float(stage.get("_gather_elapsed")), 0.6),
		"O02 restores the authored gathering cue and bounded local timing")
	_check(stage.reduced_motion and (stage.get_node("TechnicalEdition") as Label).text == media.edition_caption
		and (stage.get_node("TechnicalEdition") as Label).visible,
		"O02 consumes its replacement edition label and persisted low-motion preference")
	_check(stage.get("_media_accent") == media.accent,
		"O02 consumes the bound edition accent without replacing authored scene art")
	var story := stage.get_node("Story") as Label
	_check(story.get_theme_font_size("font_size") == 22 and story.get_theme_color("font_color") == Color.WHITE,
		"O02 story copy remains large and high-contrast")
	var emitted: Array[Dictionary] = []
	stage.presentation_checkpoint.connect(func(snapshot: Dictionary, _token: String) -> void:
		emitted.append(snapshot.duplicate(true)))
	stage.play_stage()
	_check(stage.state == "playing" and not (stage.get_node("SubtitleAnimationPlayer") as AnimationPlayer).is_playing()
		and is_equal_approx(story.modulate.a, 1.0),
		"O02 low-motion playback keeps story text fully visible without a subtitle reveal")
	_check(not emitted.is_empty() and emitted.back().get("cue_id", "") == "gathering_firewood",
		"O02 emits the first safe-continue checkpoint with its stable cue ID")
	var sound := stage.get_node("ProceduralSound") as AudioStreamPlayer
	stage.get_node("Sound").emit_signal("pressed")
	_check(sound.stream_paused and story.visible and not story.text.is_empty(),
		"O02 mute leaves the same readable story and actions available")
	stage.call("_process", 0.25)
	_check(float(stage.get("_gather_elapsed")) >= 0.84 and is_zero_approx(float(stage.call("_gather_action_progress"))),
		"O02 keeps gathering timing while the scene action stays still")
	stage.get_node("Advance").emit_signal("pressed")
	stage.call("_process", 0.4)
	var checkpoint := stage.capture_presentation_checkpoint()
	_check(checkpoint.get("cue_id", "") == "leaving_home" and float(checkpoint.get("local_elapsed", 0.0)) >= 0.39,
		"O02 checkpoint follows the leaving-home cue and preserves its bounded timer")
	_check(is_zero_approx(float(stage.call("_departure_cart_offset"))),
		"O02 reduced motion removes cart travel while local time continues")
	_check(emitted.size() >= 2 and emitted.back().get("cue_id", "") == "leaving_home",
		"O02 emits a second checkpoint at the safe authored beat transition")
	await _release_stage(stage)

	var restored := await _instantiate_stage(DEPARTURE_SCENE, "frm_event_departure_from_home", VILLAGE_MAP,
		media, checkpoint)
	if restored != null:
		_check(int(restored.get("_beat")) == 2
			and is_equal_approx(float(restored.get("_departure_elapsed")), float(checkpoint["local_elapsed"])),
			"O02 fresh scene restore resolves cue ID rather than a saved array index")
		var unknown := checkpoint.duplicate(true)
		unknown["cue_id"] = "retired_art_direction_cue"
		restored.restore_presentation_checkpoint(unknown)
		_check(int(restored.get("_beat")) == 0 and is_zero_approx(float(restored.get("_departure_elapsed"))),
			"O02 unknown cue safely falls back to the first authored beat")
		unknown["version"] = 2
		unknown["cue_id"] = "leaving_home"
		restored.restore_presentation_checkpoint(unknown)
		_check(int(restored.get("_beat")) == 0,
			"O02 unknown checkpoint version safely falls back to the first authored beat")
		unknown["version"] = {"version": 1}
		unknown["event_id"] = "frm_event_departure_from_home"
		unknown["local_elapsed"] = 1.0
		restored.restore_presentation_checkpoint(unknown)
		_check(int(restored.get("_beat")) == 0 and is_zero_approx(float(restored.get("_departure_elapsed"))),
			"O02 rejects a nonnumeric checkpoint version without converting saved objects")
		unknown["version"] = 1
		unknown["cue_id"] = "leaving_home"
		unknown["local_elapsed"] = {"seconds": 1.0}
		restored.restore_presentation_checkpoint(unknown)
		_check(int(restored.get("_beat")) == 2 and is_zero_approx(float(restored.get("_departure_elapsed"))),
			"O02 keeps the stable cue but resets malformed local timing safely")
		await _release_stage(restored)
	var replaced := await _instantiate_stage(DEPARTURE_SCENE, "frm_event_departure_from_home", VILLAGE_MAP,
		replacement_media, checkpoint)
	if replaced != null:
		_check(int(replaced.get("_beat")) == 2
			and (replaced.get_node("TechnicalEdition") as Label).text == replacement_media.edition_caption
			and replaced.get("_paper_overlay_texture") == replacement_media.texture
			and replaced.get("_media_accent") == replacement_media.accent,
			"O02 swaps the bound edition and tint while restoring the same story cue")
		await _release_stage(replaced)


func _check_formula_assessment() -> void:
	var prefs: UserPrefs = Globals.user_prefs
	prefs.reduced_motion = true
	prefs.ui_text_scale = 1.4
	prefs.high_contrast_ui = true
	var technical := load("res://resources/performances/assessment-technical.tres") as NPSPerformanceDefinition
	var replacement := load("res://resources/performances/assessment-replacement.tres") as NPSPerformanceDefinition
	_check(technical != null and replacement != null and technical.event_id == replacement.event_id
		and technical.media.size() == 1 and replacement.media.size() == 1
		and technical.validation_error().is_empty() and replacement.validation_error().is_empty(),
		"O06 technical and replacement bindings retain one approved Host event")
	if technical == null or replacement == null or technical.media.is_empty() or replacement.media.is_empty():
		return
	var media := technical.media[0] as NPSStageMedia
	var replacement_media := replacement.media[0] as NPSStageMedia
	var neutral_art := load("res://content/narrative/visuals/frm_cinematic_focus.svg") as Texture2D
	_check(media != null and replacement_media != null and neutral_art != null
		and media.texture_role == "paper_overlay" and media.texture == neutral_art
		and replacement_media.texture != media.texture
		and replacement_media.edition_caption != media.edition_caption and replacement_media.accent != media.accent,
		"O06 consumes only the declared neutral paper-overlay texture role")
	if media == null or replacement_media == null or neutral_art == null:
		return
	var fresh := await _instantiate_stage(FORMULA_SCENE, "frm_event_formula_assessment", VALLEY_MAP, media)
	if fresh != null:
		_check((fresh.get_node("TechnicalEdition") as Label).visible
			and fresh.get("_paper_overlay_texture") == neutral_art,
			"O06 displays its edition label and paper overlay on a fresh non-resume entry")
		await _release_stage(fresh)
	var fallback := await _instantiate_stage(FORMULA_SCENE, "frm_event_formula_assessment", VALLEY_MAP)
	if fallback != null:
		_check(not (fallback.get_node("TechnicalEdition") as Label).visible
			and fallback.get("_paper_overlay_texture") == null and fallback.get("_media_accent") == Color.TRANSPARENT,
			"O06 no-media entry keeps the original caption and vector-scene fallback")
		await _release_stage(fallback)
	var start_snapshot := {"version": 1, "event_id": "frm_event_formula_assessment",
		"cue_id": "formula_assessment_han", "local_elapsed": 0.0}
	var stage := await _instantiate_stage(FORMULA_SCENE, "frm_event_formula_assessment", VALLEY_MAP,
		media, start_snapshot)
	if stage == null:
		return
	_check(int(stage.get("_beat")) == 1 and stage.reduced_motion,
		"O06 restores the stable examination cue in low-motion mode")
	_check((stage.get_node("TechnicalEdition") as Label).visible
		and (stage.get_node("TechnicalEdition") as Label).text == media.edition_caption
		and stage.get("_media_accent") == media.accent,
		"O06 independently consumes its replacement edition label and accent")
	var caption := stage.get_node("OpeningBeatCaption") as Label
	var speaker := stage.get_node("OpeningBeatSpeaker") as Label
	_check(caption.get_theme_font_size("font_size") == 25
		and caption.get_theme_color("font_color") == Color.WHITE
		and speaker.get_theme_color("font_color") == Color.WHITE,
		"O06 caption and speaker follow large high-contrast settings")
	var checkpoints: Array[Dictionary] = []
	stage.presentation_checkpoint.connect(func(snapshot: Dictionary, _token: String) -> void:
		checkpoints.append(snapshot.duplicate(true)))
	stage.play_stage()
	var focus_at_start := float(stage.get("_camera_focus_x"))
	var zoom_at_start := float(stage.get("_camera_zoom"))
	await get_tree().create_timer(0.2).timeout
	_check(stage.get("_camera_tween") == null and is_equal_approx(float(stage.get("_camera_focus_x")), focus_at_start)
		and is_equal_approx(float(stage.get("_camera_zoom")), zoom_at_start)
		and is_equal_approx(float(stage.call("_cooling_pulse")), 0.5),
		"O06 low-motion playback freezes camera and pulsing while the scene clock runs")
	_check(float(stage.get("_motion_time")) >= 0.19,
		"O06 keeps the local presentation clock and manual beat timing intact")
	stage.apply_presentation_preferences(false)
	_check(is_zero_approx(float(stage.call("_visual_motion_time")))
		and is_equal_approx(float(stage.call("_cooling_pulse")), 0.5),
		"O06 disabling reduced motion resumes from a neutral visual time")
	await get_tree().create_timer(0.12).timeout
	_check(float(stage.call("_visual_motion_time")) > 0.1
		and not is_equal_approx(float(stage.call("_cooling_pulse")), 0.5),
		"O06 normal authored motion resumes without a timing jump")
	stage.apply_presentation_preferences(true)
	stage.call("_advance")
	_check(int(stage.get("_beat")) == 2 and stage.get("_camera_tween") == null
		and is_equal_approx(float(stage.get("_camera_focus_x")), float(stage.get("_event_beats")[2]["focus_x"])),
		"O06 continue advances the authored beat and snaps directly to its target framing")
	_check(checkpoints.size() >= 2 and checkpoints.back().get("cue_id", "") == "formula_assessment_wrist_sensation",
		"O06 emits stable cue checkpoints only at initial play and continue transitions")
	var checkpoint := stage.capture_presentation_checkpoint()
	await _release_stage(stage)
	var restored := await _instantiate_stage(FORMULA_SCENE, "frm_event_formula_assessment", VALLEY_MAP,
		media, checkpoint)
	if restored != null:
		_check(int(restored.get("_beat")) == 2
			and str(restored.get("_event_beats")[2]["cue"]) == "formula_assessment_wrist_sensation",
			"O06 fresh scene restore resolves the stable authored cue")
		var unknown := checkpoint.duplicate(true)
		unknown["cue_id"] = "cue_from_removed_edition"
		restored.restore_presentation_checkpoint(unknown)
		_check(int(restored.get("_beat")) == 0 and str(restored.get("_event_beats")[0]["cue"]) == "formula_assessment_zhang",
			"O06 unknown cue falls back to the event's first authored beat")
		unknown["version"] = 2
		unknown["cue_id"] = "formula_assessment_han_unease"
		restored.restore_presentation_checkpoint(unknown)
		_check(int(restored.get("_beat")) == 0,
			"O06 unknown checkpoint version safely falls back to the first authored beat")
		unknown["version"] = {"version": 1}
		unknown["event_id"] = "frm_event_formula_assessment"
		unknown["cue_id"] = "formula_assessment_han_unease"
		unknown["local_elapsed"] = 0.0
		restored.restore_presentation_checkpoint(unknown)
		_check(int(restored.get("_beat")) == 0,
			"O06 rejects a nonnumeric checkpoint version without converting saved objects")
		unknown["version"] = 1
		unknown["cue_id"] = "formula_assessment_wrist_sensation"
		unknown["local_elapsed"] = {"seconds": 1.0}
		restored.restore_presentation_checkpoint(unknown)
		_check(int(restored.get("_beat")) == 0,
			"O06 rejects malformed local elapsed data at the stable first beat")
		await _release_stage(restored)
	var replaced := await _instantiate_stage(FORMULA_SCENE, "frm_event_formula_assessment", VALLEY_MAP,
		replacement_media, checkpoint)
	if replaced != null:
		_check(int(replaced.get("_beat")) == 2
			and (replaced.get_node("TechnicalEdition") as Label).text == replacement_media.edition_caption
			and replaced.get("_paper_overlay_texture") == replacement_media.texture
			and replaced.get("_media_accent") == replacement_media.accent,
			"O06 swaps the bound edition and tint while restoring the same story cue")
		await _release_stage(replaced)


func _check_first_layer() -> void:
	Globals.user_prefs.reduced_motion = true
	var stage := await _instantiate_stage(FIRST_LAYER_SCENE, "frm_event_first_layer_recovery", VALLEY_MAP,
		null, {"version": 1, "event_id": "frm_event_first_layer_recovery",
			"cue_id": "first_layer_treated", "local_elapsed": 0.0})
	if stage == null:
		return
	_check(int(stage.get("_beat")) == 3 and stage.reduced_motion,
		"shared CH8/9 consumer resolves the CH9 treatment cue in low-motion mode")
	_check(stage.get("_paper_overlay_texture") == null,
		"CH9 no-media entry keeps the original scene surface")
	stage.play_stage()
	var focus := float(stage.get("_camera_focus_x"))
	var zoom := float(stage.get("_camera_zoom"))
	stage.apply_presentation_preferences(true)
	stage.call("_advance")
	_check(stage.state == "completed" and stage.get("_camera_tween") == null
		and is_equal_approx(float(stage.get("_camera_focus_x")), focus)
		and is_equal_approx(float(stage.get("_camera_zoom")), zoom),
		"CH9 last beat completes with the same fixed result and no animated camera")
	await _release_stage(stage)


func _check_motion_stage() -> void:
	Globals.user_prefs.reduced_motion = true
	var packed := load(MOTION_SCENE) as PackedScene
	_check(packed != null, "existing motion Stage scene loads")
	if packed == null:
		return
	var stage := packed.instantiate() as NPSStage
	add_child(stage)
	await get_tree().process_frame
	stage.prepare({"event_id": "motion-preference-regression", "token": "motion-preference-regression"}, null, {})
	stage.play_stage()
	var motif := stage.get_node("Motif") as ColorRect
	_check(stage.reduced_motion and stage.get("animation") == null and is_zero_approx(motif.rotation),
		"motion Stage presents its motif at a static neutral angle when reduced motion is enabled")
	stage.pause_stage()
	stage.resume_stage()
	_check(stage.state == "playing" and is_zero_approx(motif.rotation)
		and (stage.get_node("Pause") as Button).text == "暂停演出",
		"motion Stage preserves pause/resume and provides a clear static-presentation control label")
	stage.apply_presentation_preferences(false)
	await get_tree().process_frame
	_check(stage.get("animation") != null and not is_zero_approx(motif.rotation),
		"motion Stage restores its authored loop when reduced motion is turned off")
	stage.apply_presentation_preferences(true)
	_check(stage.get("animation") == null and is_zero_approx(motif.rotation),
		"motion Stage stops the loop immediately when reduced motion is turned on")
	stage.get_node("Next").emit_signal("pressed")
	_check(stage.state == "completed", "motion Stage keeps its normal continue outcome")
	await _release_stage(stage)
