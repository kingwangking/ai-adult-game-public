extends Node
## Isolated NPS lifecycle and authored-input regression for the CH0076-CH0095 candidate.
## This runner mounts only the candidate Stage; it never starts Host, Save or campaign code.

const EVENT_ID := "frm_event_caixia_raid"
const MAP_ID := "u3_frm_map_caixia_gate_cliff"
const SCENE_PATH := "res://scenes/nps/frm_caixia_raid.tscn"
const CUE_PATH := "res://content/narrative/frm_caixia_raid_cues.json"
const AUDIO_EXIT_QUIESCENCE = preload("res://tests/support/audio_exit_quiescence.gd")
const CR06B_ART_TRIAL_ENV := "FRM_NPS_CAIXIA_CR06B_ART_TRIAL"
const CR06B_ART_TRIAL_PATH := "res://internal_art/nps-caixia-cr06b-viewport-dot01/cr06b_death_contract_1024x576_v01.png"
const CR06B_ART_TRIAL_SIZE := Vector2i(1024, 576)
const CR07B_ART_TRIAL_ENV := "FRM_NPS_CAIXIA_CR07B_ART_TRIAL"
const CR07B_ART_TRIAL_PATH := "res://internal_art/nps-caixia-cr07b-viewport-dot01/cr07b_gold_shield_1024x576_v01.png"
const CR07B_ART_TRIAL_SIZE := Vector2i(1024, 576)
const UI_INK_ART_TRIAL_ENV := "FRM_UI_INK_ART_TRIAL"

var _passed := 0
var _failures: Array[String] = []
var _previous_ui_ink_art_environment := ""

func _ready() -> void:
	# Keep this test coordinator alive while the actual SceneTree pause path runs.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_previous_ui_ink_art_environment = OS.get_environment(UI_INK_ART_TRIAL_ENV)
	OS.set_environment(UI_INK_ART_TRIAL_ENV, "1")
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
		print("FRM_CAIXIA_PASS ", label)
	else:
		_failures.append(label)
		push_error("FRM_CAIXIA_FAIL " + label)

func _run() -> void:
	_check_audio_profiles()
	await _check_cr06b_trial_modes()
	await _check_cr07b_gold_shield_trial_modes()
	await _check_unmapped_visual_fallback()
	_check_candidate_contract()
	await _check_fail_closed_context()

	var prefs: UserPrefs = Globals.user_prefs
	var original_text_scale := prefs.ui_text_scale if prefs != null else 1.0
	var original_high_contrast := prefs.high_contrast_ui if prefs != null else false
	if prefs != null:
		prefs.ui_text_scale = 1.4
		prefs.high_contrast_ui = true
	var stage := await _make_stage()
	if prefs != null:
		prefs.ui_text_scale = original_text_scale
		prefs.high_contrast_ui = original_high_contrast
	if stage == null:
		_finish()
		return
	_check("prepared Stage status invites the player to start", stage.state == "ready"
		and str(stage.call("_status_copy")) == "演出已就绪，按继续开始。")
	var cues: Array[String] = []
	var outcomes: Array[String] = []
	var outcome_tokens: Array[String] = []
	var host_interactions: Array[String] = []
	stage.cue_reached.connect(func(cue_id: String, _token: String) -> void: cues.append(cue_id))
	stage.presentation_finished.connect(func(outcome: String, token: String) -> void:
		outcomes.append(outcome)
		outcome_tokens.append(token)
	)
	stage.interaction_requested.connect(func(checkpoint: String, _value: String, _token: String) -> void:
		host_interactions.append(checkpoint)
	)
	stage.play_stage()
	var cinematic := stage.get_node("CinematicArt") as FRMCinematicArt
	var cue_sound := stage.get_node("ProceduralCueAccent") as AudioStreamPlayer
	var ambient := stage.get_node("ProceduralSound") as AudioStreamPlayer
	var caption_motion := stage.get_node("SubtitleAnimationPlayer") as AnimationPlayer
	var focus_glow := stage.get_node("CinematicArt/CameraRig/FocusGlow") as TextureRect
	var fireline_overlay := stage.get_node("CinematicArt/CameraRig/FirelineFocusOverlay") as Node2D
	var story := stage.get_node("Story") as Label
	var detail := stage.get_node("Detail") as Label
	var reading_panel := stage.get_node("ReadingPanel") as ColorRect
	_check("Caixia SVG resolves through the imported resource path",
		ResourceLoader.exists(FRMCinematicArt.CAIXIA_ATLAS) and cinematic.atlas_available)
	_check("cinematic focus glow resolves through its imported resource path", focus_glow.texture != null)
	_check("atlas reading panel sits behind separated story and detail captions",
		reading_panel.color.a >= 0.85 and reading_panel.get_index() < story.get_index()
		and story.position.y + story.size.y <= detail.position.y
		and reading_panel.position.y >= (stage.get_node("Skip") as Button).position.y
			+ (stage.get_node("Skip") as Button).size.y)
	_check("valid event/map prepares under the existing NPS lifecycle", stage.state == "playing" and cues == ["frm_caixia_warning_sound_and_firelight"])
	_check("candidate uses local audio routed to existing Music and SFX buses",
		ambient.stream is AudioStreamWAV and ambient.bus == "Music" and cue_sound.bus == "SFX")
	_check("caption honors the saved large-text and high-contrast preferences", prefs != null
		and story.get_theme_font_size("font_size") == 20 and story.get_theme_color("font_color") == Color.WHITE)
	_check_caixia_paper_button_modes(stage, prefs)
	_check("opening warning cue selects its generated alarm accent", cue_sound.stream is AudioStreamWAV
		and cue_sound.playing and FRMCaixiaCueAudio.category_for(cues[0]) == "alarm")
	_check("first beat is sourced to the night alarm", stage.get_node("Story").text.contains("警哨") and stage.get_node("Story").text.contains("火光"))
	_check("opening status names both observations still needed", str(stage.get_node("Status").text) == "先听警报，再查看远处火光。")
	stage._process(0.12)
	caption_motion.advance(0.12)
	_check("subtitle enters with a short readable AnimationPlayer cue", caption_motion.is_playing()
		and story.visible and story.modulate.a > 0.0 and story.modulate.a < 1.0)
	_check("muted and audible states both retain an audio description", str(stage.get_node("SoundFallback").text).contains("音效字幕：警笛与远处钟声"))
	_check_visual_cue(stage, "night_alarm", 0)
	_check("stage does not mount a Conductor or request Host checkpoints", stage.get_node_or_null("NPSConductor") == null and host_interactions.is_empty())
	cinematic._process(0.1)
	_check("opening camera drift and focus lighting run only while the Stage is active",
		cinematic.is_active and (stage.get_node("CinematicArt/CameraRig") as Control).scale.x > 1.0
		and focus_glow.modulate.a > 0.0 and not fireline_overlay.visible)
	if OS.get_cmdline_user_args().has("--capture-caixia-night"):
		await get_tree().process_frame
		_capture_stage_viewport("caixia-night-atlas-before-look")

	stage.pause_stage()
	_check("pause suspends local ambience, cue accent and camera motion", stage.state == "paused"
		and stage.get_node("ProceduralSound").stream_paused and cue_sound.stream_paused and not cinematic.is_active)
	_check("pause disables the local Skip control until playback resumes", (stage.get_node("Skip") as Button).disabled)
	_check("paused status says playback can resume at the current operation", str(stage.get_node("Status").text) == "演出已暂停；继续后可从当前操作接上。")
	var camera_before_pause: Vector2 = (stage.get_node("CinematicArt/CameraRig") as Control).scale
	var subtitle_alpha_before_pause := story.modulate.a
	var transition_elapsed_before_pause := float(cinematic.get("_transition_elapsed"))
	stage._process(0.5)
	cinematic._process(0.5)
	await get_tree().create_timer(0.55, true).timeout
	_check("pause freezes camera and subtitle pacing", (stage.get_node("CinematicArt/CameraRig") as Control).scale == camera_before_pause
		and is_equal_approx(story.modulate.a, subtitle_alpha_before_pause)
		and is_equal_approx(float(cinematic.get("_transition_elapsed")), transition_elapsed_before_pause))
	_click(stage, "Action")
	_check("paused button input cannot complete the warning beat", stage.get_node("Advance").disabled and stage.get("_heard_warning") == false)
	stage.resume_stage()
	caption_motion.advance(0.1)
	_check("resume restores the same beat, ambience, accent and camera", stage.state == "playing"
		and not stage.get_node("ProceduralSound").stream_paused and not cue_sound.stream_paused
		and cinematic.is_active and int(stage.get("_beat")) == 0)
	_click(stage, "Sound")
	_check("player can mute ambience and cue accents together", stage.get_node("Sound").text == "声景：关"
		and stage.get_node("ProceduralSound").stream_paused and cue_sound.stream_paused)
	_click(stage, "Sound")
	_check("player can restore both local audio layers", stage.get_node("Sound").text == "声景：开"
		and not stage.get_node("ProceduralSound").stream_paused and not cue_sound.stream_paused)

	_click(stage, "Action")
	_check("warning listening records its own source cue", stage.get("_heard_warning") == true and cues.has("frm_caixia_observe_warning_sequence"))
	_check("opening status names firelight as the remaining observation", str(stage.get_node("Status").text) == "还需查看远处火光。")
	_check("cannot leave the alarm before both observations", stage.get_node("Advance").disabled)
	_click(stage, "Inspect")
	_check("firelight inspection exposes no hidden enemy plan", str(stage.get_node("Detail").text).contains("具体敌方部署仍不可见") and stage.get("_seen_firelight") == true)
	_check("opening status marks both observations ready to advance", str(stage.get_node("Status").text) == "警报与火光均已查看，可以继续。")
	stage._process(0.22)
	_check("looking at the fireline shifts the existing focus overlay toward the distant fires",
		bool(stage.get("_fireline_focus_active")) and focus_glow.position.x > 0.0 and focus_glow.position.y > 0.0
		and focus_glow.size.x < cinematic.size.x and focus_glow.size.y < cinematic.size.y
		and fireline_overlay.visible and fireline_overlay.modulate.a > 0.0)
	if OS.get_cmdline_user_args().has("--capture-caixia-night"):
		await get_tree().create_timer(0.28).timeout
		await get_tree().process_frame
		_capture_stage_viewport("caixia-night-atlas-fireline-focused")
	_check("warning beat becomes advanceable only after sound and sight", not stage.get_node("Advance").disabled)
	_advance(stage)
	_check("the next shot clears the opening fireline crop instead of carrying stale focus",
		focus_glow.position == Vector2.ZERO and focus_glow.size == cinematic.size and not fireline_overlay.visible)
	_check("testimony is identified as Li Feiyu's report", stage.get_node("Story").text.contains("厉飞雨讲述") and stage.get_node("Detail").text.contains("厉飞雨的回报"))
	_check_visual_cue(stage, "route_choice", 1)
	var old_backdrop := stage.get_node("CinematicArt/CameraRig/PreviousBackdrop") as TextureRect
	var new_backdrop := stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
	cinematic._process(0.1)
	_check("cue cut crossfades the old illustration into the new cue", old_backdrop.texture != null
		and old_backdrop.modulate.a > 0.0 and old_backdrop.modulate.a < 1.0
		and new_backdrop.modulate.a > 0.0 and new_backdrop.modulate.a < 1.0
		and (stage.get_node("CinematicArt/Transition") as ColorRect).color.a > 0.0)
	_check("route report selects a softer movement accent without changing its cue ID",
		cues.back() == "frm_caixia_li_report_to_li_house"
		and FRMCaixiaCueAudio.category_for(cues.back()) == "movement"
		and cue_sound.stream is AudioStreamWAV)

	_click(stage, "ChoiceA")
	_check("forest-edge scouting route changes local camera selection", stage.get("_route") == "forest_edge" and cues.has("frm_caixia_route_selected_forest_edge"))
	_check("route status names the remaining camera inputs", str(stage.get_node("Status").text) == "镜头推进 0/3；继续推进。")
	_click(stage, "Action")
	_check("one of three route inputs tells the player to keep advancing", str(stage.get_node("Status").text) == "镜头推进 1/3；继续推进。")
	for _step in range(ROUTE_STEPS_REQUIRED - 1):
		_click(stage, "Action")
	_check("chosen route requires three local movement inputs", int(stage.get("_route_steps")) == ROUTE_STEPS_REQUIRED and stage.get_node("Advance").disabled == false)
	_check("completed route status invites the next beat", str(stage.get_node("Status").text) == "取景线已推进 3/3，可以继续。")
	_check("route remains a staging view rather than a Canon branch", stage.get_node("Detail").text.contains("不改变韩立的会合决定"))
	_advance(stage)
	_check("forest encounter gives a retryable timing operation", stage.get("_beat") == 2 and not stage.get_node("Action").disabled)
	_check_visual_cue(stage, "forest_approach", 2)
	var timing_overlay := stage.get_node_or_null("TimingLaneOverlay") as Node2D
	var action_button := stage.get_node("Action") as Button
	var advance_button := stage.get_node("Advance") as Button
	_check("forest timing lane draws above the cinematic art and below player controls",
		timing_overlay != null and timing_overlay.visible
		and timing_overlay.get_index() > cinematic.get_index()
		and timing_overlay.get_index() < action_button.get_index()
		and timing_overlay.get_index() < advance_button.get_index())
	var timing_window: Rect2 = stage.call("_timing_window_rect")
	var timing_track: Rect2 = timing_overlay.get("track_rect") if timing_overlay != null else Rect2()
	var sound_fallback := stage.get_node("SoundFallback") as Label
	var status_label := stage.get_node("Status") as Label
	_check("combat timing lane marks the complete accepted input window",
		stage.call("_uses_timing_lane")
		and is_equal_approx(timing_window.position.x, 23.0 + (0.54 - 0.13) * 326.0)
		and is_equal_approx(timing_window.end.x, 23.0 + (0.54 + 0.13) * 326.0)
		and timing_window.size.x > 80.0)
	_check("timing lane labels clear the existing audio and status lines",
		is_equal_approx(timing_track.position.y, 225.0)
		and timing_track.end.y < timing_track.position.y + timing_track.size.y * 0.5 + 10.0
		and timing_track.position.y + timing_track.size.y * 0.5 + 20.0 < sound_fallback.position.y
		and sound_fallback.position.y < status_label.position.y)
	if OS.get_cmdline_user_args().has("--capture-caixia-timing-lane"):
		await get_tree().create_timer(0.22).timeout
		stage.set("_timing_phase", 0.54)
		stage.call("_sync_timing_lane_overlay")
		for _frame in range(2):
			await get_tree().process_frame
		_capture_stage_viewport("caixia-forest-signal-timing-lane")
		stage.set("_timing_phase", 0.0)
		stage.call("_sync_timing_lane_overlay")
	_click(stage, "Action")
	_check("missed signal timing is local and retryable", not stage.get("_operation_done") and str(stage.get_node("Detail").text).contains("对准节拍"))
	_check("unfinished signal timing status still explains the bright-window action", str(stage.get_node("Status").text).contains("等待光点进入亮区"))
	stage.set("_timing_phase", 0.54)
	_click(stage, "Action")
	_check("timed forest input presents Quhun's fixed capture cue", stage.get("_operation_done") and cues.has("frm_caixia_forest_signal_timed"))
	_check("completed signal timing status no longer asks for another input", str(stage.get_node("Status").text) == "本段节奏已记录，可以继续。")
	_advance(stage)
	_check_visual_cue(stage, "peak_disguise", 3)
	_check("timing lane hides when the next route beat has no timing action",
		not stage.call("_uses_timing_lane") and timing_overlay != null and not timing_overlay.visible)

	_click(stage, "ChoiceB")
	_check("peak entry offers a second local route view", stage.get("_route") == "crowd_right")
	_check("peak route status names the required camera movement", str(stage.get_node("Status").text) == "镜头推进 0/3；继续推进。")
	for _step in range(ROUTE_STEPS_REQUIRED):
		_click(stage, "Action")
	_check("peak route camera reaches its fixed disguised entry", int(stage.get("_route_steps")) == ROUTE_STEPS_REQUIRED and stage.get_node("Story").text.contains("曲魂留山下"))
	_check("peak route completion is reflected in the status", str(stage.get_node("Status").text) == "取景线已推进 3/3，可以继续。")
	_advance(stage)
	_check_visual_cue(stage, "small_hall_collapse", 4)
	cinematic._process(0.9)
	_check("small-hall camera settles on the impact framing within its authored short beat",
		is_equal_approx((stage.get_node("CinematicArt/CameraRig") as Control).scale.x, 1.10)
		and old_backdrop.texture == null and is_equal_approx(new_backdrop.modulate.a, 1.0))

	_click(stage, "Inspect")
	_check("peak collapse threat is distinguished from the demonstrated proof", stage.get_node("Detail").text.contains("随后证明只摧毁一座小石殿"))
	_check("action-specific audio caption follows the soft inspect cue instead of the beat impact cue",
		cues.back() == "frm_caixia_inspect_claim_vs_evidence"
		and FRMCaixiaCueAudio.category_for(cues.back()) == "soft"
		and str(stage.get_node("SoundFallback").text).contains("音效字幕：轻提示音")
		and cue_sound.playing)
	_click(stage, "Action")
	_check("mistimed tremor cue does not change the mountain result", not stage.get("_operation_done") and not str(stage.get_node("Detail").text).contains("坍塌、深坑显现"))
	stage.set("_timing_phase", 0.54)
	_click(stage, "Action")
	_check("timed camera cue shows only the small hall and crater", stage.get("_operation_done") and str(stage.get_node("Detail").text).contains("没有验证整峰"))
	_check("completed trap timing status marks the beat ready", str(stage.get_node("Status").text).contains("本段节奏已记录，可以继续"))
	_check("scene never draws or states a whole-peak collapse as fact", stage.get_node("Story").text.contains("小石殿塌陷") and stage.get_node("Detail").text.contains("没有验证整峰"))
	var previous_backdrop := stage.get_node("CinematicArt/CameraRig/PreviousBackdrop") as TextureRect
	var cue_backdrop := stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
	get_tree().paused = true
	_advance(stage)
	await get_tree().create_timer(0.62, true).timeout
	var death_contract_crossfade_completed: bool = (cinematic.current_cue == "death_contract"
		and int(stage.get("_beat")) == 5
		and cue_backdrop.texture == cinematic.trial_frames.get("death_contract", cue_backdrop.texture)
		and is_equal_approx(cue_backdrop.modulate.a, 1.0)
		and previous_backdrop.texture == null
		and is_equal_approx(previous_backdrop.modulate.a, 0.0)
		and float(cinematic.get("_transition_elapsed")) >= FRMCinematicArt.TRANSITION_SECONDS)
	get_tree().paused = false
	_check("death-contract crossfade completes while the world SceneTree is paused", death_contract_crossfade_completed)
	_check_visual_cue(stage, "death_contract", 5)

	_check("contract roster starts at zero on both sides", int(stage.get("_left_roster_count")) == 0 and int(stage.get("_right_roster_count")) == 0)
	for _batch in range(4):
		_click(stage, "ChoiceA")
		_click(stage, "ChoiceB")
	_check("partial roster status shows both live counts without claiming completion",
		str(stage.get_node("Status").text) == "名册：七玄门 40/50，联军 40/50。" and stage.get_node("Advance").disabled)
	_click(stage, "ChoiceA")
	_click(stage, "ChoiceB")
	_check("player verifies the exact fifty-versus-fifty source count", int(stage.get("_left_roster_count")) == 50 and int(stage.get("_right_roster_count")) == 50 and not stage.get_node("Advance").disabled)
	_check("complete roster status clearly allows continuation", str(stage.get_node("Status").text) == "七玄门与联军名册均为 50/50，可以继续。")
	_check("death-contract exit condition is readable", stage.get_node("Story").text.contains("仅一方全灭"))
	_advance(stage)
	_check_visual_cue(stage, "gold_shield", 6)

	for _hit in range(SHIELD_HITS_REQUIRED):
		stage.set("_timing_phase", 0.54)
		_click(stage, "Action")
	_check("shield timing is a presentation skill with an unbroken fixed shield", int(stage.get("_shield_timed_hits")) == SHIELD_HITS_REQUIRED and stage.get_node("Detail").text.contains("仍未被击破"))
	_check("completed shield status marks the beat ready without changing the outcome", str(stage.get_node("Status").text) == "本段节奏已记录，可以继续。")
	_advance(stage)
	_check_visual_cue(stage, "gray_talisman", 7)

	stage.set("_timing_phase", 0.54)
	_click(stage, "Action")
	_check("grey-light cue locks the fixed talisman capture", stage.get("_operation_done") and cues.has("frm_caixia_han_takes_talisman"))
	_check("talisman timing status reflects the completed cue", str(stage.get_node("Status").text).contains("本段节奏已记录，可以继续"))
	_check("fatal and surviving master facts stay source-bounded", stage.get_node("Story").text.contains("儒生身亡") and stage.get_node("Story").text.contains("灰衣剑客重伤"))
	_advance(stage)
	_check_visual_cue(stage, "fixed_victory", 8)

	for _timing in range(FINAL_TIMING_HITS_REQUIRED):
		stage.set("_timing_phase", 0.54)
		_click(stage, "Action")
	_check("two camera timings reach the fixed deaths and victory", int(stage.get("_final_timing_hits")) == FINAL_TIMING_HITS_REQUIRED and stage.get_node("Detail").text.contains("七玄门获胜"))
	_check("victory timing status reflects both completed cues", str(stage.get_node("Status").text).contains("本段节奏已记录，可以继续"))
	_check("no rescue, loss or bonus branch is exposed", stage.get_node("Story").text.contains("击杀贾天龙") and not stage.get_node("Story").text.contains("经验"))
	_advance(stage)

	_check("aftermath separates the lightning rumor from Han's return", stage.get("_beat") == 9 and stage.get_node("Story").text.contains("五日后回神手谷"))
	_check_visual_cue(stage, "retreat_rumor", 9)
	_check("false rumor must be reviewed as a rumor, not promoted to Canon", stage.get_node("Advance").disabled)
	_click(stage, "ChoiceA")
	_check("rumor status identifies the remaining verification", str(stage.get_node("Status").text) == "还需查看天雷死讯的传言。")
	_click(stage, "ChoiceB")
	_check("both the observed outcome and false rumor can be compared", not stage.get_node("Advance").disabled and bool(stage.get("_checked_rumor")))
	_check("completed rumor comparison says the player can return to the map", str(stage.get_node("Status").text) == "战况与讹传均已核对，可以回到地图。")
	_advance(stage)
	_check("candidate completes by Stage signal only", outcomes == ["completed"] and outcome_tokens == ["test:" + EVENT_ID] and host_interactions.is_empty())
	_check("completed status describes the map return", str(stage.call("_status_copy")) == "演出已完成，可以返回地图。")
	var completed_state := stage.state
	stage.state = "failed"
	_check("failed status accurately returns the player to the map", str(stage.call("_status_copy")) == "演出启动失败，请返回地图。")
	stage.state = completed_state
	stage.skip_stage()
	stage.abort_stage()
	_check("completed result cannot be returned again by later terminal calls",
		outcomes == ["completed"] and outcome_tokens == ["test:" + EVENT_ID]
		and host_interactions.is_empty() and stage.state == "completed")
	_check("completion clears captions and local cue content", not story.visible and story.text.is_empty()
		and not (stage.get_node("Detail") as Label).visible and not cinematic.visible)
	_check("all source beat cues were presented in order", _has_ordered_story_cues(cues))

	stage.cleanup_stage()
	stage.prepare({"event_id": EVENT_ID, "map_id": MAP_ID, "token": "test:readonly-replay"}, null, {})
	_check("cleanup plus prepare resets route, counters, timing, subtitle and beat for replay", stage.state == "ready"
		and int(stage.get("_beat")) == 0 and str(stage.get("_route")).is_empty()
		and int(stage.get("_left_roster_count")) == 0 and int(stage.get("_shield_timed_hits")) == 0
		and story.visible and story.text.contains("警哨"))
	stage.play_stage()
	_click(stage, "Sound")
	_click(stage, "Skip")
	_check("muted replay skip returns the Stage skipped outcome without a Host interaction", outcomes == ["completed", "skipped"] and host_interactions.is_empty() and stage.state == "skipped")
	_check("skipped status stays neutral about the resolved story outcome", str(stage.call("_status_copy")) == "演出已跳过。")
	stage.skip_stage()
	_check("read-only replay returns one skipped outcome after repeated skip", outcomes == ["completed", "skipped"]
		and outcome_tokens == ["test:" + EVENT_ID, "test:readonly-replay"]
		and host_interactions.is_empty() and not stage.get_node("ProceduralSound").playing
		and not cue_sound.playing and not stage.get_node("ProceduralSound").stream_paused)
	_check("skip clears subtitles before the read-only Stage is released", not story.visible and story.text.is_empty())
	_check("skip stops both procedural layers and clears the cinematic overlay", not stage.get_node("ProceduralSound").playing
		and not cue_sound.playing and not cinematic.visible and cinematic.current_cue.is_empty()
		and not cinematic.is_active and cinematic.mouse_filter == Control.MOUSE_FILTER_IGNORE
		and not caption_motion.is_playing() and not caption_motion.is_animation_active())
	stage.cleanup_stage()
	stage.prepare({"event_id": EVENT_ID, "map_id": MAP_ID, "token": "test:abort-replay"}, null, {})
	stage.play_stage()
	stage.abort_stage()
	_check("aborted status names the interrupted presentation", str(stage.call("_status_copy")) == "演出已中止。")
	_check("replayed abort clears audio, motion and overlay without resolving a new outcome",
		outcomes == ["completed", "skipped", "aborted"] and host_interactions.is_empty()
		and not story.visible and story.text.is_empty()
		and not stage.get_node("ProceduralSound").playing and not cue_sound.playing
		and not cinematic.visible and cinematic.current_cue.is_empty() and not cinematic.is_active
		and cinematic.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	stage.finish_stage("completed")
	_check("aborted replay cannot report a later completion or Host settlement",
		outcomes == ["completed", "skipped", "aborted"] and host_interactions.is_empty()
		and outcome_tokens == ["test:" + EVENT_ID, "test:readonly-replay", "test:abort-replay"]
		and stage.state == "aborted")
	stage.cleanup_stage()
	_check("detached status does not imply that playback has begun", str(stage.call("_status_copy")) == "演出尚未开始。")
	stage.queue_free()
	await get_tree().process_frame

	var fallback := await _make_stage(0, "res://content/narrative/missing_frm_caixia_cues.json")
	if fallback != null:
		fallback.play_stage()
		_check("missing local Cue file uses embedded source-grounded text fallback", fallback.get("_using_fallback_data") and fallback.get_node("Story").text.contains("警哨"))
		_check("invalid procedural audio has visible silent fallback", fallback.get_node("ProceduralSound").stream == null
			and fallback.get_node("ProceduralCueAccent").stream == null and fallback.get_node("SoundFallback").text.contains("静音"))
		var fallback_outcomes: Array[String] = []
		fallback.presentation_finished.connect(func(outcome: String, _token: String) -> void: fallback_outcomes.append(outcome))
		fallback.abort_stage()
		_check("fallback abort stays a local aborted presentation", fallback_outcomes == ["aborted"] and fallback.state == "aborted")
		fallback.queue_free()
		await get_tree().process_frame

	var visual_fallback := await _make_stage(-1, "", "res://content/narrative/visuals/missing_caixia_atlas.svg")
	if visual_fallback != null:
		var visual_fallback_cues: Array[String] = []
		var visual_fallback_interactions: Array[String] = []
		visual_fallback.cue_reached.connect(func(cue_id: String, _token: String) -> void: visual_fallback_cues.append(cue_id))
		visual_fallback.interaction_requested.connect(func(checkpoint: String, _value: String, _token: String) -> void: visual_fallback_interactions.append(checkpoint))
		visual_fallback.play_stage()
		_check("missing atlas uses the existing drawn fallback while audio and captions continue",
			not (visual_fallback.get_node("CinematicArt") as FRMCinematicArt).atlas_available
			and visual_fallback.get_node("SoundFallback").text.contains("视效资源不可用")
			and visual_fallback.get_node("ProceduralSound").stream is AudioStreamWAV
			and visual_fallback.get_node("CinematicArt/CameraRig/Backdrop").texture == null
			and visual_fallback.get_node("Story").text.contains("警哨")
			and visual_fallback_cues == ["frm_caixia_warning_sound_and_firelight"])
		_click(visual_fallback, "Action")
		_click(visual_fallback, "Inspect")
		_check("art fallback preserves the existing cue sequence and Host boundary",
			visual_fallback_cues == ["frm_caixia_warning_sound_and_firelight", "frm_caixia_observe_warning_sequence", "frm_caixia_observe_firelight"]
			and visual_fallback_interactions.is_empty() and bool(visual_fallback.get("_seen_firelight")))
		if OS.get_cmdline_user_args().has("--capture-caixia-night"):
			await get_tree().create_timer(0.5).timeout
			await get_tree().process_frame
			_capture_stage_viewport("caixia-night-fallback-fireline-focused")
		visual_fallback.abort_stage()
		visual_fallback.cleanup_stage()
		_check("fallback abort removes local audio and visual state", not visual_fallback.get_node("ProceduralSound").playing
			and not visual_fallback.get_node("ProceduralCueAccent").playing
			and not (visual_fallback.get_node("CinematicArt") as FRMCinematicArt).visible
			and not (visual_fallback.get_node("CinematicArt") as FRMCinematicArt).is_active)
		visual_fallback.queue_free()
		await get_tree().process_frame

	_finish()

func _check_audio_profiles() -> void:
	var alarm := FRMCaixiaCueAudio.build_accent("frm_caixia_warning_sound_and_firelight", 22000)
	var alarm_repeat := FRMCaixiaCueAudio.build_accent("frm_caixia_warning_sound_and_firelight", 22000)
	var impact := FRMCaixiaCueAudio.build_accent("frm_caixia_small_hall_falls", 22000)
	var shield := FRMCaixiaCueAudio.build_accent("frm_caixia_shield_timing_1", 22000)
	var flight := FRMCaixiaCueAudio.build_accent("frm_caixia_han_takes_talisman", 22000)
	var combat := FRMCaixiaCueAudio.build_accent("frm_caixia_goldlight_falls", 22000)
	var contract := FRMCaixiaCueAudio.build_accent("frm_caixia_fifty_each_death_contract", 22000)
	var rumor := FRMCaixiaCueAudio.build_accent("frm_caixia_retreat_and_false_rumor", 22000)
	var all_profiles_available := (
		alarm is AudioStreamWAV and impact is AudioStreamWAV
		and shield is AudioStreamWAV and flight is AudioStreamWAV and combat is AudioStreamWAV
		and contract is AudioStreamWAV and rumor is AudioStreamWAV
	)
	_check("environment, impact, shield, flight, combat, contract and rumor cues create local WAV accents", all_profiles_available)
	if not all_profiles_available:
		return
	_check("combat and environment cue profiles are audibly distinct waveforms",
		alarm.data != impact.data and impact.data != shield.data and shield.data != flight.data
		and flight.data != combat.data and combat.data != contract.data and contract.data != rumor.data)
	_check("Caixia cues map death-contract tension and rumor aftermath to their own tones",
		FRMCaixiaCueAudio.category_for("frm_caixia_fifty_each_death_contract") == "contract"
		and FRMCaixiaCueAudio.category_for("frm_caixia_retreat_and_false_rumor") == "rumor")
	_check("procedural cue accents are deterministic for replay", alarm.data == alarm_repeat.data)
	_check("cue lookup rejects empty IDs and invalid sample rates for silent fallback",
		FRMCaixiaCueAudio.build_accent("", 22000) == null
		and FRMCaixiaCueAudio.build_accent("frm_caixia_warning_sound_and_firelight", 0) == null)

func _check_cr06b_trial_modes() -> void:
	var previous_environment := OS.get_environment(CR06B_ART_TRIAL_ENV)
	OS.set_environment(CR06B_ART_TRIAL_ENV, "0")
	var disabled_stage := await _make_stage()
	if disabled_stage != null:
		var disabled_cinematic := disabled_stage.get_node("CinematicArt") as FRMCinematicArt
		disabled_cinematic.present_cue("death_contract")
		var disabled_backdrop := disabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
		var disabled_frame := disabled_backdrop.texture as AtlasTexture if disabled_backdrop.texture is AtlasTexture else null
		_check("CR06B art trial remains disabled without the explicit opt-in flag",
			not disabled_cinematic.trial_frames.has("death_contract") and disabled_frame != null
			and disabled_frame.region == Rect2(Vector2(640, 720), Vector2(640, 360)))
		disabled_stage.cleanup_stage()
		disabled_stage.queue_free()
		await get_tree().process_frame

	OS.set_environment(CR06B_ART_TRIAL_ENV, "1")
	var enabled_stage := await _make_stage()
	if enabled_stage != null:
		var enabled_cinematic := enabled_stage.get_node("CinematicArt") as FRMCinematicArt
		var staged_file_exists := FileAccess.file_exists(CR06B_ART_TRIAL_PATH)
		var enabled_texture := enabled_cinematic.trial_frames.get("death_contract") as Texture2D
		if staged_file_exists:
			_check("CR06B opt-in consumes the SHA-checked 1024x576 viewport sidecar",
				enabled_texture != null and enabled_texture.get_size() == Vector2(CR06B_ART_TRIAL_SIZE))
		else:
			print("FRM_CAIXIA_CR06B_TRIAL_ON_NOT_RUN reason=sidecar_not_staged_in_project")
		if enabled_texture != null:
			enabled_cinematic.present_cue("death_contract")
			var trial_backdrop := enabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
			_check("CR06B death-contract art fills the real Stage cinematic bounds",
				enabled_cinematic.position == Vector2.ZERO and enabled_cinematic.size == enabled_stage.size
				and trial_backdrop.texture == enabled_texture and enabled_texture.get_size() == Vector2(CR06B_ART_TRIAL_SIZE))

		# Force a missing-sidecar path even on a machine where the candidate is staged.
		enabled_stage.call("_load_private_stills", "user://frm-caixia-cr06b-missing-trial-root")
		enabled_cinematic.reset_visual()
		enabled_cinematic.present_cue("death_contract")
		var fallback_backdrop := enabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
		var fallback_frame := fallback_backdrop.texture as AtlasTexture if fallback_backdrop.texture is AtlasTexture else null
		_check("missing or rejected CR06B sidecar falls back to the existing death-contract atlas",
			not enabled_cinematic.trial_frames.has("death_contract") and fallback_frame != null
			and fallback_frame.region == Rect2(Vector2(640, 720), Vector2(640, 360)))

		var corrupt_root := "user://frm-caixia-cr06b-bad-sha-%d" % Time.get_ticks_usec()
		var corrupt_relative_path := "internal_art/nps-caixia-cr06b-viewport-dot01/cr06b_death_contract_1024x576_v01.png"
		var corrupt_path := corrupt_root.path_join(corrupt_relative_path)
		var corrupt_absolute_path := ProjectSettings.globalize_path(corrupt_path)
		var directory_result := DirAccess.make_dir_recursive_absolute(corrupt_absolute_path.get_base_dir())
		var corrupt_file := FileAccess.open(corrupt_path, FileAccess.WRITE) if directory_result == OK or directory_result == ERR_ALREADY_EXISTS else null
		if corrupt_file != null:
			corrupt_file.store_string("not-the-approved-cr06b-image")
			corrupt_file.close()
			enabled_stage.call("_load_private_stills", corrupt_root)
			enabled_cinematic.reset_visual()
			enabled_cinematic.present_cue("death_contract")
			fallback_backdrop = enabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
			fallback_frame = fallback_backdrop.texture as AtlasTexture if fallback_backdrop.texture is AtlasTexture else null
			_check("CR06B bytes with an unapproved SHA are rejected before image decode and retain atlas art",
				not enabled_cinematic.trial_frames.has("death_contract") and fallback_frame != null
				and fallback_frame.region == Rect2(Vector2(640, 720), Vector2(640, 360)))
			DirAccess.remove_absolute(corrupt_absolute_path)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(corrupt_root.path_join("internal_art/nps-caixia-cr06b-viewport-dot01")))
			DirAccess.remove_absolute(ProjectSettings.globalize_path(corrupt_root.path_join("internal_art")))
			DirAccess.remove_absolute(ProjectSettings.globalize_path(corrupt_root))
		else:
			_check("CR06B bad-SHA fixture can be created", false)

		if enabled_texture != null and OS.get_cmdline_user_args().has("--capture-caixia-night"):
			# Negative-path checks above clear the candidate frame; restore the approved
			# private still before using this isolated Stage for the optional capture.
			enabled_stage.call("_load_private_stills")
			enabled_cinematic.reset_visual()
			if enabled_cinematic.trial_frames.has("death_contract"):
				await _capture_cr06b_death_contract_trial(enabled_stage)
			else:
				_check("approved CR06B sidecar reloads before the optional native capture", false)
			enabled_stage.call("_reset_performance")
		enabled_stage.cleanup_stage()
		enabled_stage.queue_free()
		await get_tree().process_frame
	OS.set_environment(CR06B_ART_TRIAL_ENV, previous_environment)

func _check_cr07b_gold_shield_trial_modes() -> void:
	var previous_cr06b_environment := OS.get_environment(CR06B_ART_TRIAL_ENV)
	var previous_cr07b_environment := OS.get_environment(CR07B_ART_TRIAL_ENV)
	OS.set_environment(CR06B_ART_TRIAL_ENV, "0")
	OS.set_environment(CR07B_ART_TRIAL_ENV, "0")
	var disabled_stage := await _make_stage()
	if disabled_stage != null:
		var disabled_cinematic := disabled_stage.get_node("CinematicArt") as FRMCinematicArt
		disabled_cinematic.present_cue("gold_shield")
		var disabled_backdrop := disabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
		var disabled_frame := disabled_backdrop.texture as AtlasTexture if disabled_backdrop.texture is AtlasTexture else null
		_check("CR07B stays disabled without its own explicit trial flag and uses the gold-shield atlas frame",
			not disabled_cinematic.trial_frames.has("gold_shield") and disabled_frame != null
			and disabled_frame.region == Rect2(Vector2(0, 1080), Vector2(640, 360)))
		var authored_gold_profile: Dictionary = FRMCinematicArt.CAMERA_PROFILE["gold_shield"]
		disabled_cinematic.set_active(true)
		disabled_cinematic._process(FRMCinematicArt.CAMERA_SECONDS_BY_CUE["gold_shield"])
		var disabled_camera_rig := disabled_stage.get_node("CinematicArt/CameraRig") as Control
		_check("gold-shield atlas fallback keeps its original authored camera framing",
			disabled_camera_rig.position == Vector2(7.0, -1.0)
			and is_equal_approx(disabled_camera_rig.scale.x, 1.085)
			and authored_gold_profile["pan"] == Vector2(7.0, -1.0)
			and is_equal_approx(float(authored_gold_profile["zoom"]), 1.085))
		disabled_cinematic.set_active(false)
		disabled_stage.cleanup_stage()
		disabled_stage.queue_free()
		await get_tree().process_frame

	OS.set_environment(CR07B_ART_TRIAL_ENV, "1")
	var enabled_stage := await _make_stage()
	if enabled_stage != null:
		var enabled_cinematic := enabled_stage.get_node("CinematicArt") as FRMCinematicArt
		var staged_file_exists := FileAccess.file_exists(CR07B_ART_TRIAL_PATH)
		# An explicit project root makes the ignored sidecar test work from either
		# the editor or the standalone Godot console runner.
		enabled_stage.call("_load_private_stills", ProjectSettings.globalize_path("res://"))
		var enabled_texture := enabled_cinematic.trial_frames.get("gold_shield") as Texture2D
		if staged_file_exists:
			_check("CR07B opt-in consumes the delivered SHA-checked 1024x576 gold-shield still",
				enabled_texture != null and enabled_texture.get_size() == Vector2(CR07B_ART_TRIAL_SIZE)
				and enabled_cinematic.trial_frames.keys() == ["gold_shield"])
		else:
			print("FRM_CAIXIA_CR07B_TRIAL_ON_NOT_RUN reason=sidecar_not_staged_in_project")
			_check("missing CR07B source sidecar leaves the optional trial map empty", enabled_texture == null
				and not enabled_cinematic.trial_frames.has("gold_shield"))

		var trial_backdrop := enabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
		if enabled_texture != null:
			enabled_cinematic.present_cue("death_contract")
			var contract_backdrop := enabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
			var contract_frame := contract_backdrop.texture as AtlasTexture if contract_backdrop.texture is AtlasTexture else null
			_check("CR07B does not replace the separate death-contract cue",
				not enabled_cinematic.trial_frames.has("death_contract") and contract_frame != null
				and contract_frame.region == Rect2(Vector2(640, 720), Vector2(640, 360)))
			enabled_cinematic.present_cue("gold_shield")
			trial_backdrop = enabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
			var fireline_overlay := enabled_stage.get_node("CinematicArt/CameraRig/FirelineFocusOverlay") as Node2D
			var stage_draw_source: String = enabled_stage.get_script().source_code
			_check("gold-shield uses the single existing backdrop and suppresses procedural actor art",
				enabled_cinematic.atlas_available and enabled_cinematic.current_cue == "gold_shield"
				and trial_backdrop.texture == enabled_texture and not fireline_overlay.visible
				and stage_draw_source.contains("if not _cinematic.atlas_available:")
				and stage_draw_source.contains("_draw_current_visual(panel)"))
			var authored_gold_profile: Dictionary = FRMCinematicArt.CAMERA_PROFILE["gold_shield"]
			var trial_gold_profile: Dictionary = enabled_cinematic.get("_profile")
			_check("CR07B copies and overrides only the gold-shield camera framing",
				is_equal_approx(float(trial_gold_profile.get("zoom", 0.0)), 1.0)
				and trial_gold_profile.get("pan", Vector2.ONE) == Vector2.ZERO
				and is_equal_approx(float(authored_gold_profile.get("zoom", 0.0)), 1.085)
				and authored_gold_profile.get("pan", Vector2.ZERO) == Vector2(7.0, -1.0)
				and trial_gold_profile.get("focus", Color.BLACK) == authored_gold_profile.get("focus", Color.WHITE)
				and is_equal_approx(float(trial_gold_profile.get("light", 0.0)), float(authored_gold_profile.get("light", 0.0))))
			var trial_camera_rig := enabled_stage.get_node("CinematicArt/CameraRig") as Control
			var trial_focus_glow := enabled_stage.get_node("CinematicArt/CameraRig/FocusGlow") as TextureRect
			var trial_transition := enabled_stage.get_node("CinematicArt/Transition") as ColorRect
			enabled_cinematic.set_active(true)
			enabled_cinematic._process(0.2)
			_check("CR07B full-frame cutaway avoids crop while retaining focus and fade",
				trial_camera_rig.scale == Vector2.ONE and trial_camera_rig.position == Vector2.ZERO
				and trial_focus_glow.modulate.a > 0.0 and trial_transition.color.a > 0.0)
			enabled_cinematic._process(1.0)
			_check("CR07B remains unzoomed and centered after the authored camera interval",
				trial_camera_rig.scale == Vector2.ONE and trial_camera_rig.position == Vector2.ZERO)
			enabled_cinematic.set_active(false)
			enabled_cinematic.present_cue("gray_talisman")
			var following_frame := trial_backdrop.texture as AtlasTexture if trial_backdrop.texture is AtlasTexture else null
			_check("following gray-talisman cue returns to its own atlas frame",
				following_frame != null and following_frame.region == Rect2(Vector2(640, 1080), Vector2(640, 360)))
		else:
			enabled_cinematic.present_cue("gold_shield")
			var fallback_frame := trial_backdrop.texture as AtlasTexture if trial_backdrop.texture is AtlasTexture else null
			_check("missing CR07B candidate preserves the gold-shield atlas frame",
				fallback_frame != null and fallback_frame.region == Rect2(Vector2(0, 1080), Vector2(640, 360)))

		# Enter the artwork through the real Stage sequence so its original timing
		# count and pause/resume behavior are exercised with the CR07B still enabled.
		enabled_cinematic.reset_visual()
		enabled_stage.play_stage()
		_click(enabled_stage, "Action")
		_click(enabled_stage, "Inspect")
		_advance(enabled_stage)
		_click(enabled_stage, "ChoiceA")
		for _step in range(ROUTE_STEPS_REQUIRED):
			_click(enabled_stage, "Action")
		_advance(enabled_stage)
		enabled_stage.set("_timing_phase", 0.54)
		_click(enabled_stage, "Action")
		_advance(enabled_stage)
		_click(enabled_stage, "ChoiceB")
		for _step in range(ROUTE_STEPS_REQUIRED):
			_click(enabled_stage, "Action")
		_advance(enabled_stage)
		enabled_stage.set("_timing_phase", 0.54)
		_click(enabled_stage, "Action")
		_advance(enabled_stage)
		for _batch in range(5):
			_click(enabled_stage, "ChoiceA")
			_click(enabled_stage, "ChoiceB")
		_advance(enabled_stage)
		trial_backdrop = enabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
		var cue_uses_expected_backdrop := trial_backdrop.texture == enabled_texture if enabled_texture != null else (
			trial_backdrop.texture is AtlasTexture
			and (trial_backdrop.texture as AtlasTexture).region == Rect2(Vector2(0, 1080), Vector2(640, 360)))
		_check("real Stage route presents CR07B only at the gold-shield cue", int(enabled_stage.get("_beat")) == 6
			and enabled_cinematic.current_cue == "gold_shield" and cue_uses_expected_backdrop)
		await get_tree().create_timer(0.32).timeout
		await get_tree().process_frame
		var shield_reading_panel := enabled_stage.get_node("ReadingPanel") as ColorRect
		var shield_story := enabled_stage.get_node("Story") as Label
		var shield_detail := enabled_stage.get_node("Detail") as Label
		var shield_status := enabled_stage.get_node("Status") as Label
		var enabled_caption_motion := enabled_stage.get_node("SubtitleAnimationPlayer") as AnimationPlayer
		var enabled_subtitle_animation := enabled_caption_motion.get_animation("subtitle_enter") as Animation
		var subtitle_position_track := enabled_subtitle_animation.find_track(NodePath("Story:position"), Animation.TYPE_VALUE)
		var subtitle_positions_match_trial := false
		if subtitle_position_track >= 0 and enabled_subtitle_animation.track_get_key_count(subtitle_position_track) == 2:
			var subtitle_start_position: Vector2 = enabled_subtitle_animation.track_get_key_value(subtitle_position_track, 0)
			var subtitle_end_position: Vector2 = enabled_subtitle_animation.track_get_key_value(subtitle_position_track, 1)
			subtitle_positions_match_trial = subtitle_start_position == Vector2(422, 82) and subtitle_end_position == Vector2(422, 78)
		_check("CR07B reading panel uncovers the shield edge while keeping caption bounds and text wrapping",
			shield_reading_panel.position == Vector2(414, 74) and shield_reading_panel.size == Vector2(210, 193)
			and shield_story.position.x == 422.0 and shield_story.size.x == 198.0 and is_equal_approx(shield_story.size.y, 128.0)
			and shield_detail.position.x == 422.0 and shield_detail.size == Vector2(198, 52)
			and shield_story.position.x + shield_story.size.x <= 620.0
			and shield_detail.position.x + shield_detail.size.x <= 620.0
			and shield_story.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART
			and shield_detail.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART
			and shield_reading_panel.color.a >= 0.85
			and subtitle_positions_match_trial)
		_check("shield timing hint names the visible bright region", shield_status.text.contains("等待光点进入亮区")
			and not shield_status.text.contains("圆环"))
		var camera_rig := enabled_stage.get_node("CinematicArt/CameraRig") as Control
		enabled_stage.pause_stage()
		var camera_before_pause := camera_rig.scale
		enabled_cinematic._process(0.5)
		_check("CR07B respects Stage pause and freezes cinematic camera motion", enabled_stage.state == "paused"
			and not enabled_cinematic.is_active and camera_rig.scale == camera_before_pause)
		enabled_stage.resume_stage()
		_check("CR07B resumes through the existing Stage lifecycle", enabled_stage.state == "playing" and enabled_cinematic.is_active)
		for _hit in range(SHIELD_HITS_REQUIRED):
			enabled_stage.set("_timing_phase", 0.54)
			_click(enabled_stage, "Action")
		_check("CR07B leaves the original three-hit shield timing and fixed outcome unchanged",
			int(enabled_stage.get("_shield_timed_hits")) == SHIELD_HITS_REQUIRED
			and enabled_stage.get_node("Detail").text.contains("仍未被击破"))
		_advance(enabled_stage)
		var restored_reading_panel := enabled_stage.get_node("ReadingPanel") as ColorRect
		var restored_story := enabled_stage.get_node("Story") as Label
		var restored_detail := enabled_stage.get_node("Detail") as Label
		_check("next authored cue restores the original reading panel geometry",
			enabled_cinematic.current_cue == "gray_talisman"
			and restored_reading_panel.position == Vector2(366, 74) and restored_reading_panel.size == Vector2(258, 193)
			and restored_story.position.x == 374.0 and restored_story.size.x == 246.0 and is_equal_approx(restored_story.size.y, 128.0)
			and restored_detail.position.x == 374.0 and restored_detail.size == Vector2(246, 52))
		await get_tree().create_timer(0.32).timeout
		await get_tree().process_frame
		var restored_subtitle_animation := enabled_caption_motion.get_animation("subtitle_enter") as Animation
		var restored_position_track := restored_subtitle_animation.find_track(NodePath("Story:position"), Animation.TYPE_VALUE)
		var restored_subtitle_x := -1.0
		if restored_position_track >= 0 and restored_subtitle_animation.track_get_key_count(restored_position_track) == 2:
			var restored_subtitle_start: Vector2 = restored_subtitle_animation.track_get_key_value(restored_position_track, 0)
			restored_subtitle_x = restored_subtitle_start.x
		_check("next cue subtitle animation completes at the restored x origin",
			is_equal_approx(restored_subtitle_x, 374.0) and is_equal_approx(restored_story.position.x, 374.0))

		# Missing and unapproved bytes clear the trial mapping; the existing atlas
		# frame remains the visual fallback for this cue.
		enabled_stage.call("_load_private_stills", "user://frm-caixia-cr07b-missing-trial-root")
		enabled_cinematic.reset_visual()
		enabled_cinematic.present_cue("gold_shield")
		var fallback_backdrop := enabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
		var fallback_frame := fallback_backdrop.texture as AtlasTexture if fallback_backdrop.texture is AtlasTexture else null
		_check("missing CR07B sidecar falls back to the gold-shield atlas",
			not enabled_cinematic.trial_frames.has("gold_shield") and fallback_frame != null
			and fallback_frame.region == Rect2(Vector2(0, 1080), Vector2(640, 360)))

		var corrupt_root := "user://frm-caixia-cr07b-bad-sha-%d" % Time.get_ticks_usec()
		var corrupt_relative_path := "internal_art/nps-caixia-cr07b-viewport-dot01/cr07b_gold_shield_1024x576_v01.png"
		var corrupt_path := corrupt_root.path_join(corrupt_relative_path)
		var corrupt_absolute_path := ProjectSettings.globalize_path(corrupt_path)
		var directory_result := DirAccess.make_dir_recursive_absolute(corrupt_absolute_path.get_base_dir())
		var corrupt_file := FileAccess.open(corrupt_path, FileAccess.WRITE) if directory_result == OK or directory_result == ERR_ALREADY_EXISTS else null
		if corrupt_file != null:
			corrupt_file.store_string("not-the-approved-cr07b-image")
			corrupt_file.close()
			enabled_stage.call("_load_private_stills", corrupt_root)
			enabled_cinematic.reset_visual()
			enabled_cinematic.present_cue("gold_shield")
			fallback_backdrop = enabled_stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
			fallback_frame = fallback_backdrop.texture as AtlasTexture if fallback_backdrop.texture is AtlasTexture else null
			_check("unapproved CR07B SHA is rejected and retains the atlas fallback",
				not enabled_cinematic.trial_frames.has("gold_shield") and fallback_frame != null
				and fallback_frame.region == Rect2(Vector2(0, 1080), Vector2(640, 360)))
			DirAccess.remove_absolute(corrupt_absolute_path)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(corrupt_root.path_join("internal_art/nps-caixia-cr07b-viewport-dot01")))
			DirAccess.remove_absolute(ProjectSettings.globalize_path(corrupt_root.path_join("internal_art")))
			DirAccess.remove_absolute(ProjectSettings.globalize_path(corrupt_root))
		else:
			_check("CR07B bad-SHA fixture can be created", false)

		enabled_stage.cleanup_stage()
		enabled_stage.queue_free()
		await get_tree().process_frame
	OS.set_environment(CR06B_ART_TRIAL_ENV, previous_cr06b_environment)
	OS.set_environment(CR07B_ART_TRIAL_ENV, previous_cr07b_environment)

func _capture_cr06b_death_contract_trial(stage: NPSStage) -> void:
	# This opt-in is a visual capture only; do not create a live stream playback
	# that can outlive the temporary Stage when the runner exits.
	(stage.get_node("ProceduralSound") as AudioStreamPlayer).stream = null
	(stage.get_node("ProceduralCueAccent") as AudioStreamPlayer).stream = null
	stage.play_stage()
	_click(stage, "Action")
	_click(stage, "Inspect")
	_advance(stage)
	_click(stage, "ChoiceA")
	for _step in range(ROUTE_STEPS_REQUIRED):
		_click(stage, "Action")
	_advance(stage)
	stage.set("_timing_phase", 0.54)
	_click(stage, "Action")
	_advance(stage)
	_click(stage, "ChoiceB")
	for _step in range(ROUTE_STEPS_REQUIRED):
		_click(stage, "Action")
	_advance(stage)
	stage.set("_timing_phase", 0.54)
	_click(stage, "Action")
	_advance(stage)
	_check("optional native capture advances the real Stage to the death-contract beat",
		int(stage.get("_beat")) == 5 and stage.state == "playing"
		and stage.get_node("Story").text.contains("各出五十人")
		and (stage.get_node("CinematicArt") as FRMCinematicArt).current_cue == "death_contract")
	for _batch in range(5):
		_click(stage, "ChoiceA")
		_click(stage, "ChoiceB")
	await get_tree().create_timer(0.55).timeout
	await get_tree().process_frame
	await get_tree().process_frame
	_check("optional native capture retains the live 50-versus-50 roster and subtitle",
		int(stage.get("_left_roster_count")) == 50 and int(stage.get("_right_roster_count")) == 50
		and stage.get_node("Story").visible and stage.get_node("Detail").visible
		and stage.get_node("Story").text.contains("各出五十人")
		and (stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect).texture
			== (stage.get_node("CinematicArt") as FRMCinematicArt).trial_frames.get("death_contract"))
	_capture_stage_viewport("caixia-cr06b-death-contract-trial")

func _check_unmapped_visual_fallback() -> void:
	var cinematic := FRMCinematicArt.new()
	cinematic.art_pack = "caixia_raid"
	add_child(cinematic)
	await get_tree().process_frame
	var loaded := cinematic.present_cue("night_alarm")
	var previous := cinematic.get_node("CameraRig/PreviousBackdrop") as TextureRect
	var backdrop := cinematic.get_node("CameraRig/Backdrop") as TextureRect
	var rejected := cinematic.present_cue("unmapped_visual")
	_check("unmapped illustration cue hides and clears stale frames for drawn fallback",
		loaded and not rejected and not cinematic.visible and not cinematic.atlas_available
		and previous.texture == null and backdrop.texture == null
		and cinematic.fallback_reason == "visual_cue_unmapped")
	cinematic.queue_free()
	await get_tree().process_frame

func _check_candidate_contract() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CUE_PATH))
	_check("candidate Cue manifest parses as a dictionary", parsed is Dictionary)
	if not parsed is Dictionary:
		return
	_check("cue contract is registered to the Host event and map", parsed.get("candidate_only") == false and parsed.get("integration_status") == "registered_in_host_catalog_no_rewards" and parsed.get("event_id") == EVENT_ID and parsed.get("map_id") == MAP_ID)
	_check("Host story flag and skip resolution match the approved event", parsed.get("host_event_contract", {}).get("host_story_flag") == "frm.story.caixia_raid.completed" and parsed.get("host_event_contract", {}).get("skip_policy") == "skip_and_resolve")
	_check("stage contract requests no rewards, Host effects or external assets", parsed.get("host_event_contract", {}).get("rewards", []) == [] and parsed.get("host_event_contract", {}).get("host_effects", []) == [] and parsed.get("external_asset_refs", []) == [])
	var chapters: Array = parsed.get("source_chapters", [])
	_check("the cue packet pins all twenty source chapter IDs", chapters.size() == 20 and chapters[0] == "CH0076" and chapters[-1] == "CH0095")
	var age_note := str(parsed.get("provenance", {}).get("age_content_note", ""))
	_check("age note records Han's sourced stage and keeps Zhang Xiu'er nonsexual", age_note.contains("eighteen") and age_note.contains("no sexual content") and age_note.contains("not sexualized"))
	var beats: Array = parsed.get("beats", [])
	_check("cue data has ten authored beats with stable IDs", beats.size() == 10 and beats.all(func(value: Variant) -> bool: return value is Dictionary and not str(value.get("cue_id", "")).is_empty()))
	if beats.size() == 10:
		var max_caption_length := 0
		for beat in beats:
			max_caption_length = maxi(max_caption_length, str(beat.get("body", "")).length())
		_check("raid subtitles fit a short, readable caption block", max_caption_length <= 56)
		_check("small-hall cue distinguishes the claimed peak-wide mechanism from the demonstrated hall collapse", str(beats[4].get("detail", "")).contains("只有一座小石殿"))
		_check("peak-entry caption preserves who is already there and the disguise", str(beats[3].get("body", "")).contains("李长老") and str(beats[3].get("body", "")).contains("张袖儿") and str(beats[3].get("body", "")).contains("断水门衣"))
		_check("fixed victory explicitly preserves both named deaths", str(beats[8].get("body", "")).contains("金光上人") and str(beats[8].get("body", "")).contains("贾天龙") and str(beats[8].get("body", "")).contains("七玄门获胜"))

func _check_fail_closed_context() -> void:
	var packed := load(SCENE_PATH) as PackedScene
	_check("dedicated Stage Scene exists", packed != null)
	if packed == null:
		return
	var wrong_event := packed.instantiate() as NPSStage
	add_child(wrong_event)
	var event_failures: Array[String] = []
	wrong_event.stage_failed.connect(func(reason: String, _token: String) -> void: event_failures.append(reason))
	wrong_event.prepare({"event_id": "frm_event_li_stream_aid", "map_id": MAP_ID, "token": "negative:event"}, null, {})
	_check("wrong event ID fails closed before play", event_failures == ["frm_event_mismatch"] and wrong_event.state == "detached")
	wrong_event.queue_free()
	await get_tree().process_frame

	var wrong_map := packed.instantiate() as NPSStage
	add_child(wrong_map)
	var map_failures: Array[String] = []
	wrong_map.stage_failed.connect(func(reason: String, _token: String) -> void: map_failures.append(reason))
	wrong_map.prepare({"event_id": EVENT_ID, "map_id": "unexpected_map", "token": "negative:map"}, null, {})
	_check("wrong route map fails closed before play", map_failures == ["frm_map_mismatch"] and wrong_map.state == "detached")
	wrong_map.queue_free()
	await get_tree().process_frame

	var missing_token := packed.instantiate() as NPSStage
	add_child(missing_token)
	var token_failures: Array[String] = []
	missing_token.stage_failed.connect(func(reason: String, _token: String) -> void: token_failures.append(reason))
	missing_token.prepare({"event_id": EVENT_ID, "map_id": MAP_ID}, null, {})
	_check("missing playback token fails through shared lifecycle", token_failures == ["no_token"] and missing_token.state == "detached")
	missing_token.queue_free()
	await get_tree().process_frame

func _make_stage(sample_rate: int = -1, cue_path: String = "", atlas_path_override: String = "") -> NPSStage:
	var packed := load(SCENE_PATH) as PackedScene
	_check("stage scene loads from its isolated path", packed != null)
	if packed == null:
		return null
	var instance := packed.instantiate() as NPSStage
	_check("stage root implements the shared NPSStage contract", instance != null and instance.get_script().resource_path == "res://scripts/nps/stages/frm_caixia_raid.gd")
	if instance == null:
		return null
	if sample_rate >= 0:
		instance.set("sound_sample_rate", sample_rate)
	if not cue_path.is_empty():
		instance.set("cue_data_path", cue_path)
	if not atlas_path_override.is_empty():
		instance.get_node("CinematicArt").set("atlas_path_override", atlas_path_override)
	add_child(instance)
	var failures: Array[String] = []
	instance.stage_failed.connect(func(reason: String, _token: String) -> void: failures.append(reason))
	instance.prepare({"event_id": EVENT_ID, "map_id": MAP_ID, "token": "test:" + EVENT_ID}, null, {})
	await get_tree().process_frame
	_check("Stage preparation has no Host outcome work", instance.state == "ready" and failures.is_empty())
	return instance

func _check_visual_cue(stage: NPSStage, visual_key: String, frame_index: int) -> void:
	var cinematic := stage.get_node("CinematicArt") as FRMCinematicArt
	var backdrop := stage.get_node("CinematicArt/CameraRig/Backdrop") as TextureRect
	if visual_key in ["death_contract", "gold_shield"] and cinematic.trial_frames.has(visual_key):
		var trial_texture := cinematic.trial_frames[visual_key] as Texture2D
		_check("cue visual %s uses its enabled 1024x576 viewport trial still" % visual_key,
			cinematic.atlas_available and cinematic.current_cue == visual_key and backdrop.texture == trial_texture
			and trial_texture.get_size() == Vector2(CR06B_ART_TRIAL_SIZE if visual_key == "death_contract" else CR07B_ART_TRIAL_SIZE)
			and cinematic.position == Vector2.ZERO and cinematic.size == stage.size)
		return
	var atlas_frame := backdrop.texture as AtlasTexture if backdrop.texture is AtlasTexture else null
	var expected_region := Rect2(Vector2((frame_index % 2) * 640, int(frame_index / 2) * 360), Vector2(640, 360))
	_check("cue visual %s maps to its authored local frame" % visual_key,
		cinematic.atlas_available and cinematic.current_cue == visual_key and atlas_frame != null
		and atlas_frame.region == expected_region)

func _click(stage: NPSStage, node_name: String) -> void:
	var button := stage.get_node_or_null(node_name) as Button
	_check("expected local input exists: " + node_name, button != null)
	if button != null:
		button.pressed.emit()

func _advance(stage: NPSStage) -> void:
	_click(stage, "Advance")

func _has_ordered_story_cues(cues: Array[String]) -> bool:
	var expected := [
		"frm_caixia_warning_sound_and_firelight",
		"frm_caixia_li_report_to_li_house",
		"frm_caixia_quhun_captures_blue_officer",
		"frm_caixia_disguised_peak_entry",
		"frm_caixia_small_hall_trap_demonstration",
		"frm_caixia_fifty_each_death_contract",
		"frm_caixia_yellow_talisman_shield",
		"frm_caixia_gray_sword_talisman_captured",
		"frm_caixia_goldlight_and_jia_defeated",
		"frm_caixia_retreat_and_false_rumor"
	]
	var cursor := -1
	for cue in expected:
		var next_index := cues.find(cue)
		if next_index <= cursor:
			return false
		cursor = next_index
	return true

func _finish() -> void:
	await AUDIO_EXIT_QUIESCENCE.stop_and_drain(get_tree())
	print("FRM_CAIXIA_RESULT passed=", _passed, " failed=", _failures.size())
	OS.set_environment(UI_INK_ART_TRIAL_ENV, _previous_ui_ink_art_environment)
	get_tree().quit(0 if _failures.is_empty() else 2)

func _check_caixia_paper_button_modes(stage: NPSStage, prefs: UserPrefs) -> void:
	var previous_environment := OS.get_environment(UI_INK_ART_TRIAL_ENV)
	OS.set_environment(UI_INK_ART_TRIAL_ENV, "0")
	var disabled_art_stage := await _make_stage()
	if disabled_art_stage != null:
		var disabled_art_buttons: Array[Button] = [
			disabled_art_stage.get_node("Inspect") as Button,
			disabled_art_stage.get_node("Action") as Button,
			disabled_art_stage.get_node("ChoiceA") as Button,
			disabled_art_stage.get_node("ChoiceB") as Button,
			disabled_art_stage.get_node("Advance") as Button,
			disabled_art_stage.get_node("Sound") as Button,
			disabled_art_stage.get_node("Skip") as Button
		]
		_check("explicitly disabled UI art trial leaves Caixia controls on native styles",
			not bool(disabled_art_stage.get("_paper_enabled")) and _ink_button_art_styles_cleared(disabled_art_buttons))
		disabled_art_stage.cleanup_stage()
		disabled_art_stage.queue_free()
		await get_tree().process_frame
	else:
		_check("explicitly disabled UI art trial stage prepares", false)
	OS.set_environment(UI_INK_ART_TRIAL_ENV, previous_environment)
	var buttons: Array[Button] = [
		stage.get_node("Inspect") as Button,
		stage.get_node("Action") as Button,
		stage.get_node("ChoiceA") as Button,
		stage.get_node("ChoiceB") as Button,
		stage.get_node("Advance") as Button,
		stage.get_node("Sound") as Button,
		stage.get_node("Skip") as Button
	]
	var saved_scale := prefs.ui_text_scale if prefs != null else 1.0
	var saved_high_contrast := prefs.high_contrast_ui if prefs != null else false
	var advance := stage.get_node("Advance") as Button
	var native_focus_style := advance.get_theme_stylebox("focus")
	var native_disabled_color := advance.get_theme_color("font_disabled_color")
	var button_geometry: Array[Rect2] = []
	for button in buttons:
		button_geometry.append(Rect2(button.position, button.size))
	if prefs != null:
		prefs.ui_text_scale = 1.0
		prefs.high_contrast_ui = false
	stage.apply_accessibility_preferences(1.0, false)
	if bool(stage.get("_paper_enabled")):
		_check("Caixia seven native buttons receive the verified compact paper kit at 100%", _ink_button_art_styles_applied(buttons))
		_check("paper mode keeps the advance button's disabled state and readable texture", advance.disabled
			and (advance.get_theme_stylebox("disabled") as StyleBoxTexture).texture != null
			and advance.get_theme_color("font_disabled_color") == Color("6b756d"))
	else:
		print("FRM_CAIXIA_UI_ART_NOT_VERIFIED reason=verified_private_ui_kit_unavailable")
		_check("missing UI art leaves all seven native buttons on the original theme", _ink_button_art_styles_cleared(buttons))
	if prefs != null:
		prefs.ui_text_scale = 1.4
		prefs.high_contrast_ui = true
	stage.apply_accessibility_preferences(1.4, true)
	_check("high-contrast mode clears paper overrides but retains native focus and disabled text",
		_ink_button_art_styles_cleared(buttons)
		and native_focus_style != null and advance.get_theme_stylebox("focus") == native_focus_style
		and not advance.has_theme_color_override("font_disabled_color")
		and advance.get_theme_color("font_disabled_color") == native_disabled_color
		and native_disabled_color.a > 0.0 and advance.disabled)
	if prefs != null:
		prefs.ui_text_scale = 1.0
		prefs.high_contrast_ui = false
	stage.apply_accessibility_preferences(1.0, false)
	if bool(stage.get("_paper_enabled")):
		_check("returning from 140% high contrast restores all seven paper buttons", _ink_button_art_styles_applied(buttons))
	else:
		print("FRM_CAIXIA_UI_ART_NOT_VERIFIED reason=paper_style_transition_not_exercised")
	var geometry_preserved := buttons.size() == button_geometry.size()
	for index in range(mini(buttons.size(), button_geometry.size())):
		geometry_preserved = geometry_preserved and Rect2(buttons[index].position, buttons[index].size) == button_geometry[index]
	_check("100%-140% high-contrast button-style transitions do not alter control geometry", geometry_preserved)
	if prefs != null:
		prefs.ui_text_scale = saved_scale
		prefs.high_contrast_ui = saved_high_contrast
	stage.apply_accessibility_preferences(saved_scale, saved_high_contrast)

func _ink_button_art_styles_applied(buttons: Array[Button]) -> bool:
	for button in buttons:
		for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			if not button.has_theme_stylebox_override(style_name):
				return false
		var normal_style := button.get_theme_stylebox("normal") as StyleBoxTexture
		var focus_style := button.get_theme_stylebox("focus") as StyleBoxFlat
		if normal_style == null or normal_style.texture == null or focus_style == null:
			return false
		if focus_style.draw_center or focus_style.border_width_left != 3 or focus_style.border_color != Color("2f7367"):
			return false
		if not button.has_theme_color_override("font_disabled_color") or button.get_theme_color("font_disabled_color") != Color("6b756d"):
			return false
	return true

func _ink_button_art_styles_cleared(buttons: Array[Button]) -> bool:
	for button in buttons:
		for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			if button.has_theme_stylebox_override(style_name):
				return false
		for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
			if button.has_theme_color_override(color_name):
				return false
	return true

func _capture_stage_viewport(file_stem: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("FRM_CAIXIA_CAPTURE_NOT_SAVED reason=headless_renderer file=%s" % file_stem)
		return
	var directory := OS.get_user_data_dir().path_join("r2r-caixia-night-focus")
	var mkdir_result := DirAccess.make_dir_recursive_absolute(directory)
	if mkdir_result != OK and mkdir_result != ERR_ALREADY_EXISTS:
		push_error("Cannot create Caixia capture directory: %s" % directory)
		return
	var viewport_texture := get_viewport().get_texture()
	var image: Image = viewport_texture.get_image() if viewport_texture != null else null
	if image == null or image.is_empty():
		push_error("Caixia capture viewport is empty: %s" % file_stem)
		return
	var output_path := directory.path_join("%s.png" % file_stem)
	var save_result := image.save_png(output_path)
	if save_result != OK:
		push_error("Cannot save Caixia capture: %s" % output_path)
	else:
		print("FRM_CAIXIA_CAPTURE_SAVED %s size=%s" % [output_path, image.get_size()])

const ROUTE_STEPS_REQUIRED := 3
const SHIELD_HITS_REQUIRED := 3
const FINAL_TIMING_HITS_REQUIRED := 2
