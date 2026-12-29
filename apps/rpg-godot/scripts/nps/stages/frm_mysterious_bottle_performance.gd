extends NPSStage
## Local vector, text and optional audio adaptation of BOOK-FRM CH0011-CH0014.
## Candidate art/audio are internal-only trials. The Stage only reports presentation
## cues/outcomes; it never mutates Canon, inventory, quests or rewards.

const SEALED_EVENT_ID := "frm_event_mysterious_bottle_sealed"
const GREEN_LIQUID_EVENT_ID := "frm_event_mysterious_bottle_green_liquid"
const CUE_DATA_PATH := "res://content/narrative/frm_mysterious_bottle_cues.json"
const NIGHT_MARK_COUNT := 8
const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")
const NIGHT_MARK_INTERVAL_SECONDS := 0.7
const OUTDOOR_LIGHT_START_X := [164.0, 82.0, 246.0, 41.0, 287.0, 123.0, 205.0, 26.0]
const NIGHT_ENVIRONMENT_TRANSITION_SECONDS := 0.72
const BOTTLE_CAP_OPEN_SECONDS := 0.5
const GREEN_DROP_REVEAL_SECONDS := 0.72
const OPEN_BOTTLE_CAP_REST_OFFSET := Vector2(67.0, 101.0)
const A01_TRIAL_ENV := "FRM_NPS_EU02_A01_TRIAL"
const A01_ROOT_ENV := "FRM_NPS_EU02_A01_ROOT"
const A01_DEFAULT_ROOT := "internal_art"
const A01_BACKDROP_BASE_COLOR := Color("0b1117")
const A01_CAPTION_LINE_SPACING := -4
const A01_MAIN_VIEW_RECT := Rect2(126.25, 0.0, 387.5, 290.625)
const A01_CAPTION_RECT := Rect2(26.25, 256.25, 587.5, 53.75)
const A01_INSPECT_RECT := Rect2(30.0, 169.375, 580.0, 141.875)
const A01_BOTTLE_CANVAS_SIZE := Vector2i(1728, 1344)
const A01_BOTTLE_ORIGIN := Vector2(300.0, 90.0) / 1.6
const A01_BOTTLE_SCALE := 0.235 / 1.6
const A01_BOTTLE_MOUTH_ANCHOR := Vector2(849.5, 324.0)
const A01_GLYPH_FLASH_SECONDS := 1.7
const BOTTLE_CUE_AUDIO_TRIAL_ENV := "FRM_NPS_EU02_BOTTLE_CUES_DOT01_TRIAL"
const BOTTLE_CUE_AUDIO_ROOT_ENV := "FRM_NPS_EU02_BOTTLE_CUES_DOT01_ROOT"
const BOTTLE_CUE_AUDIO_DEFAULT_ROOT := "internal_art/audio-eu02-bottle-cues-dot01/audio"
const BOTTLE_CUE_AUDIO_ASSETS := {
	"cap": {
		"file": "eu02_cap_soft_release_042s_v01.wav",
		"sha256": "4386eb50e2039283cbf77ed7e44c8c79ae0aa4046755ac79bf95263522035cf0",
		"file_bytes": 40364,
		"pcm_bytes": 40320,
	},
	"drop": {
		"file": "eu02_single_drop_reveal_072s_v01.wav",
		"sha256": "38025aa44d2cfedd6e376bc7d0440c7c1f866e7c6fd4c1d27d0ae0abd04e64d5",
		"file_bytes": 69164,
		"pcm_bytes": 69120,
	},
}
const SHOTPACK_TRIAL_ENABLE_ENV := "FRM_NPS_SHOTPACK_DOT01_TRIAL"
const SHOTPACK_TRIAL_ROOT_ENV := "FRM_NPS_SHOTPACK_DOT01_ROOT"
const SHOTPACK_TRIAL_DEFAULT_ROOT := "internal_art/nps-shotpack-dot01"
const SHOTPACK_TRIAL_IMAGE_SIZE := Vector2i(285, 216)
const PRIVATE_ART_LOADER := preload("res://scripts/frm/frm_private_art_loader.gd")
const OPEN_BOTTLE_TRIAL_ROOT := "internal_art/night-bottle-open-dot01"
const OPEN_BOTTLE_TRIAL_ASSETS := {
	"body": ["open_body_285x216_v02.png", "e79e56ab150a266cbede6d3a5027a67621fd177c9be48ca968859fca20fc5458"],
	"cap": ["old_cap_285x216_v02.png", "525c22c4dca2b902c7e61947739120172847100c167e8b556940afdac7dde99a"],
}
const A01_TRIAL_ASSETS := {
	"night_indoor": {
		"path": "nps-shotpack-dot01/sources/night_skylight_empty_room_v01_ORIGINAL.png",
		"sha256": "1470ee7335cc0de7a3330255cada52249fb772eccf7853f8bc9e8323241b0910",
		"size": Vector2i(1448, 1086),
	},
	"night_outdoor": {
		"path": "nps-shotpack-dot01/sources/night_open_air_empty_ground_v01_ORIGINAL.png",
		"sha256": "722299f1d1a6a1f6df5f3e91580126dbb590678f243db8f687740c2fa9c46256",
		"size": Vector2i(1448, 1086),
	},
	"closed_bottle": {
		"path": "nps-shotpack-dot01/sources/bottle_sealed_originalscale_cutout_v01.png",
		"sha256": "5d52e9bd12608800eadbdf2752521b93e007da18ab5a9c9de9d56886cb46d284",
		"size": Vector2i(1728, 1344),
	},
	"open_body": {
		"path": "night-bottle-open-dot01/open_body_originalscale_v02.png",
		"sha256": "ea787d10fbc187ccd04fb47918248fed13cc0eda99f7b79cd4ddfd6903de32dc",
		"size": Vector2i(1728, 1344),
	},
	"open_cap": {
		"path": "night-bottle-open-dot01/old_cap_originalscale_v02.png",
		"sha256": "eb77144313e7e204f403d8e64a96d3516550093b020d308422a1ed356b20fd56",
		"size": Vector2i(1728, 1344),
	},
}
const SHOTPACK_TRIAL_ASSETS := {
	"sealed_object": {
		"path": "layers/bottle_sealed_firstbeat_object_285x216_v01.png",
		"sha256": "0eef7641fac6451b879e97aa53a3da91621a5794c19c87db724699803ade54d4",
	},
	"night_indoor": {
		"path": "layers/night_indoor_285x216_v01.png",
		"sha256": "71f71f111a6a09bfd5aded9a02797d929b8188ca452296e3ebd69485a72e58ef",
	},
	"night_outdoor": {
		"path": "layers/night_outdoor_285x216_v01.png",
		"sha256": "d54ac88ec8209cbef21e2791923792740934ce03b35d5c4d2952acdd08a24a88",
	},
}

@export_enum("sealed", "night") var performance_key: String = "sealed"
@export var expected_event_id: String = SEALED_EVENT_ID
@export var cue_data_path: String = CUE_DATA_PATH
@export_range(0, 48000, 100) var motif_sample_rate: int = 22000

const FALLBACK_EVENTS: Dictionary = {
	"sealed": {
		"event_id": SEALED_EVENT_ID,
		"source_chapters": ["CH0011", "CH0012"],
		"beats": [
			{"beat_id": "frm_bottle_shape_ch0011", "cue_id": "frm_bottle_ch0011_shape", "title": "CH0011｜瓶身近看", "body": "浅绿小瓶带凸起叶纹。韩立再试旋盖，瓶盖仍未松动。", "detail": "材质与瓶内情况未知，也未发现机关。", "visual": "sealed_surface"},
			{"beat_id": "frm_bottle_twist_ch0011", "cue_id": "frm_bottle_ch0011_failed_twists", "title": "CH0011｜张铁试拧", "body": "张铁也试着转瓶盖，没有打开；小瓶仍密封。", "detail": "韩立没有说出小瓶来历，仍把它当作自己的秘密。", "visual": "two_attempts"},
			{"beat_id": "frm_bottle_hammer_ch0012", "cue_id": "frm_bottle_ch0012_no_mark", "title": "CH0012｜锤击试验", "body": "韩立把瓶子横放废砖，用小铁锤逐次加力；瓶身无裂，也没有留下锤印。", "detail": "他停下试验；小瓶仍密封，未见破损。", "visual": "hammer_test"},
			{"beat_id": "frm_bottle_kept_ch0012", "cue_id": "frm_bottle_ch0012_stowed", "title": "CH0012｜收好小瓶", "body": "韩立把小瓶收入贴身皮袋，暂不让旁人看见；瓶盖依旧打不开。", "detail": "瓶中是否有物、用途如何，仍然未知。", "visual": "leather_pouch"}
		]
	},
	"night": {
		"event_id": GREEN_LIQUID_EVENT_ID,
		"source_chapters": ["CH0013", "CH0014"],
		"beats": [
			{"beat_id": "frm_bottle_light_ch0013_indoor", "cue_id": "frm_bottle_ch0013_first_white_light", "title": "CH0013｜天窗下的白光", "body": "夜里醒来后，韩立看见白色光丝由天窗落下，白色光点聚到手中的瓶子旁；触碰时感到冰凉。", "detail": "他先躲开，观察后确认眼前没有显出的危险，再靠近查看。", "visual": "night_indoor"},
			{"beat_id": "frm_bottle_light_ch0013_outdoors", "cue_id": "frm_bottle_ch0013_open_air", "title": "CH0013｜移到空旷处", "body": "韩立把瓶子带到无人处。片刻后，更多白色光丝从四面汇来，瓶旁形成更大的光团。", "detail": "这只是韩立所见的夜间现象；光丝来源和瓶子吸收它们的用途都未明。", "visual": "night_outdoor"},
			{"beat_id": "frm_bottle_signs_ch0014", "cue_id": "frm_bottle_ch0014_eighth_day_signs", "title": "CH0014｜第八日的变化", "body": "此后数夜反复出现光点。第八日，吸收很快停下；墨绿叶纹发亮，陌生金色字形短暂闪现后消失，瓶面留下凸起的字形。", "detail": "字形没有被辨认或转写；瓶子此前一直难以打开。", "visual": "unknown_glyphs"},
			{"beat_id": "frm_bottle_liquid_ch0014", "cue_id": "frm_bottle_ch0014_green_liquid_seen", "title": "CH0014｜瓶内一滴绿液", "body": "这次瓶盖轻松取下。瓶内只有一滴豆粒大小的碧绿色液体；它的用途未知。", "detail": "韩立没有试用这滴液体；演出在发现时结束，不推断功效或后续结果。", "visual": "opened_green_drop"}
		]
	}
}

var _beat: int = 0
var _motion_time: float = 0.0
var _detail_text: String = ""
var _showing_detail := false
var _a01_trial_active := false
var _using_fallback_data: bool = false
var _sound_enabled: bool = true
var _event_data: Dictionary = {}
var _trial_sealed_object: Texture2D
var _trial_night_indoor: Texture2D
var _trial_night_outdoor: Texture2D
var _trial_open_body: Texture2D
var _trial_open_cap: Texture2D
var _a01_night_indoor: Texture2D
var _a01_night_outdoor: Texture2D
var _a01_closed_bottle: Texture2D
var _a01_open_body: Texture2D
var _a01_open_cap: Texture2D
var _title: Label
var _source: Label
var _beat_counter: Label
var _story: Label
var _detail: Label
var _fallback_status: Label
var _inspect_button: Button
var _sound_button: Button
var _next_button: Button
var _skip_button: Button
var _caption_backplate: Panel
var _inspect_backplate: Panel
var _sound: AudioStreamPlayer
var _bottle_cue_audio_enabled := false
var _bottle_cue_players: Dictionary = {}
var _cap_cue_consumed := false
var _drop_cue_consumed := false
var _drop_cue_cancelled := false
var _beat_transition: Tween
var _paper_high_contrast := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_event_data = (FALLBACK_EVENTS.get(performance_key, FALLBACK_EVENTS["sealed"]) as Dictionary).duplicate(true)
	_load_shotpack_trial()
	_load_open_bottle_trial()
	_load_a01_trial()
	if _a01_trial_active:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_configure_bottle_cue_audio_trial()
	_build_ui()
	_refresh()

func _load_shotpack_trial() -> void:
	if OS.get_environment(SHOTPACK_TRIAL_ENABLE_ENV) != "1":
		print("FRM_NPS_SHOTPACK_DOT01_DISABLED reason=explicit_internal_trial_flag_required")
		return
	var asset_root := OS.get_environment(SHOTPACK_TRIAL_ROOT_ENV).strip_edges()
	if asset_root.is_empty():
		asset_root = OS.get_executable_path().get_base_dir().path_join(SHOTPACK_TRIAL_DEFAULT_ROOT)
	var loaded: Dictionary = {}
	for asset_key: String in SHOTPACK_TRIAL_ASSETS:
		var definition: Dictionary = SHOTPACK_TRIAL_ASSETS[asset_key]
		var relative_path := str(definition.get("path", ""))
		var expected_sha256 := str(definition.get("sha256", ""))
		var texture := _load_shotpack_texture(asset_root.path_join(relative_path), expected_sha256)
		if texture == null:
			print("FRM_NPS_SHOTPACK_DOT01_FALLBACK reason=asset_validation_failed asset=%s" % asset_key)
			return
		loaded[asset_key] = texture
	_trial_sealed_object = loaded["sealed_object"] as Texture2D
	_trial_night_indoor = loaded["night_indoor"] as Texture2D
	_trial_night_outdoor = loaded["night_outdoor"] as Texture2D
	print("FRM_NPS_SHOTPACK_DOT01_READY mode=ART_PROVISIONAL_INTERNAL_DEBUG_TRIAL image_size=%s" % str(SHOTPACK_TRIAL_IMAGE_SIZE))

func _load_open_bottle_trial() -> void:
	if OS.get_environment("FRM_NPS_OPEN_BOTTLE_DOT01_TRIAL") != "1" or _trial_sealed_object == null:
		return
	var root := OS.get_environment("FRM_NPS_OPEN_BOTTLE_DOT01_ROOT").strip_edges()
	if root.is_empty():
		root = OS.get_executable_path().get_base_dir().path_join(OPEN_BOTTLE_TRIAL_ROOT)
	if OS.has_feature("editor"):
		root = "res://" + OPEN_BOTTLE_TRIAL_ROOT
	var loaded: Dictionary = {}
	for layer in ["body", "cap"]:
		var entry: Array = OPEN_BOTTLE_TRIAL_ASSETS[layer]
		var texture := PRIVATE_ART_LOADER.load_png(root.path_join(str(entry[0])), str(entry[1]), SHOTPACK_TRIAL_IMAGE_SIZE)
		if texture == null:
			print("FRM_NPS_OPEN_BOTTLE_TRIAL_REJECTED layer=%s fallback=procedural_open_bottle" % layer)
			return
		loaded[layer] = texture
	_trial_open_body = loaded["body"]
	_trial_open_cap = loaded["cap"]
	print("FRM_NPS_OPEN_BOTTLE_TRIAL_ACTIVE scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")

func _load_a01_trial() -> void:
	if OS.get_environment(A01_TRIAL_ENV) != "1":
		print("FRM_NPS_EU02_A01_DISABLED reason=explicit_internal_trial_flag_required")
		return
	if performance_key != "night":
		print("FRM_NPS_EU02_A01_DISABLED reason=night_event_only")
		return
	var asset_root := OS.get_environment(A01_ROOT_ENV).strip_edges()
	if asset_root.is_empty():
		if OS.has_feature("editor"):
			asset_root = "res://" + A01_DEFAULT_ROOT
		else:
			asset_root = OS.get_executable_path().get_base_dir().path_join(A01_DEFAULT_ROOT)
	var loaded: Dictionary = {}
	for asset_key: String in A01_TRIAL_ASSETS:
		var definition: Dictionary = A01_TRIAL_ASSETS[asset_key]
		var expected_size: Vector2i = definition.get("size", Vector2i.ZERO)
		var texture := PRIVATE_ART_LOADER.load_png(
			asset_root.path_join(str(definition.get("path", ""))),
			str(definition.get("sha256", "")), expected_size)
		if texture == null:
			print("FRM_NPS_EU02_A01_REJECTED asset=%s reason=missing_sha_size_or_decode fallback=existing_stage" % asset_key)
			return
		loaded[asset_key] = texture
	_a01_night_indoor = loaded["night_indoor"] as Texture2D
	_a01_night_outdoor = loaded["night_outdoor"] as Texture2D
	_a01_closed_bottle = loaded["closed_bottle"] as Texture2D
	_a01_open_body = loaded["open_body"] as Texture2D
	_a01_open_cap = loaded["open_cap"] as Texture2D
	_a01_trial_active = true
	print("FRM_NPS_EU02_A01_READY scope=PRIVATE_SCOPED_TRIAL assets=5 source=A01")

func _configure_bottle_cue_audio_trial() -> void:
	if OS.get_environment(BOTTLE_CUE_AUDIO_TRIAL_ENV) != "1":
		print("FRM_NPS_EU02_BOTTLE_CUES_DOT01_DISABLED reason=explicit_internal_trial_flag_required")
		return
	if performance_key != "night":
		print("FRM_NPS_EU02_BOTTLE_CUES_DOT01_DISABLED reason=night_event_only")
		return
	if AudioServer.get_bus_index("SFX") < 0:
		print("FRM_NPS_EU02_BOTTLE_CUES_DOT01_REJECTED reason=sfx_bus_missing fallback=procedural_score")
		return
	var root := OS.get_environment(BOTTLE_CUE_AUDIO_ROOT_ENV).strip_edges()
	if root.is_empty():
		if OS.has_feature("editor"):
			root = "res://" + BOTTLE_CUE_AUDIO_DEFAULT_ROOT
		else:
			root = OS.get_executable_path().get_base_dir().path_join(BOTTLE_CUE_AUDIO_DEFAULT_ROOT)
	var loaded := 0
	for cue_name: String in BOTTLE_CUE_AUDIO_ASSETS:
		var definition: Dictionary = BOTTLE_CUE_AUDIO_ASSETS[cue_name]
		var path := root.path_join(str(definition["file"]))
		var file := FileAccess.open(path, FileAccess.READ) if FileAccess.file_exists(path) else null
		if file == null:
			print("FRM_NPS_EU02_BOTTLE_CUES_DOT01_REJECTED cue=%s reason=missing_size_or_sha fallback=procedural_score" % cue_name)
			continue
		var file_size := file.get_length()
		file.close()
		if file_size != int(definition["file_bytes"]) \
			or FileAccess.get_sha256(path).to_lower() != str(definition["sha256"]):
			print("FRM_NPS_EU02_BOTTLE_CUES_DOT01_REJECTED cue=%s reason=missing_size_or_sha fallback=procedural_score" % cue_name)
			continue
		var stream := AudioStreamWAV.load_from_file(path)
		if stream == null \
			or stream.format != AudioStreamWAV.FORMAT_16_BITS \
			or stream.mix_rate != 48000 \
			or stream.stereo \
			or stream.data.size() != int(definition["pcm_bytes"]):
			print("FRM_NPS_EU02_BOTTLE_CUES_DOT01_REJECTED cue=%s reason=wav_format_or_decode fallback=procedural_score" % cue_name)
			continue
		stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
		var player := AudioStreamPlayer.new()
		player.name = "Bottle%sSFX" % cue_name.capitalize()
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		player.bus = "SFX"
		player.volume_db = -8.0
		player.max_polyphony = 1
		player.stream = stream
		add_child(player)
		_bottle_cue_players[cue_name] = player
		loaded += 1
	if loaded > 0:
		_bottle_cue_audio_enabled = true
		print("FRM_NPS_EU02_BOTTLE_CUES_DOT01_ACTIVE cues=%d scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % loaded)

func _load_shotpack_texture(path: String, expected_sha256: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		push_warning("FRM NPS shotpack image is missing; existing vector fallback remains active: %s" % path)
		return null
	var actual_sha256 := FileAccess.get_sha256(path).to_lower()
	if actual_sha256 != expected_sha256:
		push_warning("FRM NPS shotpack image SHA mismatch; existing vector fallback remains active: %s" % path)
		return null
	var image := Image.new()
	var load_error := image.load(path)
	if load_error != OK or image.get_size() != SHOTPACK_TRIAL_IMAGE_SIZE:
		push_warning("FRM NPS shotpack image size/load mismatch; existing vector fallback remains active: %s" % path)
		return null
	return ImageTexture.create_from_image(image)

func prepare(context: Dictionary, media: Resource, checkpoint: Dictionary) -> void:
	var received_event := str(context.get("event_id", ""))
	token = str(context.get("token", ""))
	if received_event != expected_event_id:
		stage_failed.emit("frm_event_mismatch", token)
		return
	if not _load_event_data():
		stage_failed.emit("frm_cue_event_mismatch", token)
		return
	_beat = 0
	_motion_time = 0.0
	_detail_text = ""
	_sound_enabled = true
	_cap_cue_consumed = false
	_drop_cue_consumed = false
	_drop_cue_cancelled = false
	if is_instance_valid(_sound_button):
		_sound_button.text = "声音：开"
	_refresh()
	super.prepare(context, media, checkpoint)

func _load_event_data() -> bool:
	_using_fallback_data = true
	var fallback_event: Dictionary = FALLBACK_EVENTS.get(performance_key, {})
	if fallback_event.is_empty() or str(fallback_event.get("event_id", "")) != expected_event_id:
		return false
	_event_data = fallback_event.duplicate(true)
	if not FileAccess.file_exists(cue_data_path):
		return true
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(cue_data_path))
	if not parsed is Dictionary:
		return true
	var candidates: Variant = parsed.get("events", [])
	if not candidates is Array:
		return true
	for candidate_value in candidates:
		if not candidate_value is Dictionary:
			continue
		var candidate: Dictionary = candidate_value
		if str(candidate.get("key", "")) != performance_key:
			continue
		if str(candidate.get("event_id", "")) != expected_event_id:
			return false
		var beats: Variant = candidate.get("beats", null)
		if not beats is Array or (beats as Array).is_empty():
			return true
		for beat_value in beats:
			if not beat_value is Dictionary or str(beat_value.get("cue_id", "")).is_empty():
				return true
		_event_data = candidate.duplicate(true)
		_using_fallback_data = false
		return true
	return true

func play_stage() -> void:
	super.play_stage()
	if state != "playing":
		return
	_start_sound()
	_refresh()
	_emit_current_cue()

func pause_stage() -> void:
	super.pause_stage()
	if state == "paused" and is_instance_valid(_sound) and _sound.stream != null:
		_sound.stream_paused = true
	if state == "paused":
		_set_bottle_cue_players_paused(true)
	if state == "paused" and is_instance_valid(_beat_transition) and _beat_transition.is_valid():
		_beat_transition.pause()
	_refresh()

func resume_stage() -> void:
	super.resume_stage()
	if state == "playing":
		_start_sound()
		if is_instance_valid(_beat_transition) and _beat_transition.is_valid():
			_beat_transition.play()
	_refresh()

func finish_stage(outcome: String = "completed") -> void:
	if state not in ["playing", "paused"]:
		return
	_stop_sound()
	if is_instance_valid(_beat_transition):
		_beat_transition.kill()
	super.finish_stage(outcome)

func skip_stage() -> void:
	_stop_sound()
	if is_instance_valid(_beat_transition):
		_beat_transition.kill()
	super.skip_stage()

func abort_stage() -> void:
	_stop_sound()
	if is_instance_valid(_beat_transition):
		_beat_transition.kill()
	super.abort_stage()

func cleanup_stage() -> void:
	_stop_sound()
	if is_instance_valid(_beat_transition):
		_beat_transition.kill()
	super.cleanup_stage()

func _process(delta: float) -> void:
	if state != "playing":
		return
	var visual := _current_visual()
	if visual in ["night_indoor", "night_outdoor", "unknown_glyphs", "opened_green_drop", "hammer_test"]:
		var previous_motion_time := _motion_time
		_motion_time += delta
		_check_drop_cue_threshold(visual, previous_motion_time, _motion_time)
		queue_redraw()


func _night_mark_count_at(visual: String, elapsed_seconds: float) -> int:
	match visual:
		"night_indoor":
			return 1
		"night_outdoor":
			return mini(NIGHT_MARK_COUNT, 1 + maxi(0, floori(maxf(elapsed_seconds, 0.0) / NIGHT_MARK_INTERVAL_SECONDS)))
		"unknown_glyphs", "opened_green_drop":
			return NIGHT_MARK_COUNT
		_:
			return 0


func _night_light_stream_count(indoor: bool, elapsed_seconds: float) -> int:
	if indoor:
		return 5
	return 2 + _night_mark_count_at("night_outdoor", elapsed_seconds)


func _night_environment_transition_fraction_at(elapsed_seconds: float) -> float:
	return smoothstep(0.0, NIGHT_ENVIRONMENT_TRANSITION_SECONDS, maxf(elapsed_seconds, 0.0))


func _bottle_cap_open_fraction_at(elapsed_seconds: float) -> float:
	return smoothstep(0.0, BOTTLE_CAP_OPEN_SECONDS, maxf(elapsed_seconds, 0.0))


func _bottle_cap_rect_at(elapsed_seconds: float, cx: float = 164.0, cy: float = 188.0) -> Rect2:
	var closed_cap := Rect2(cx - 13.0, cy - 82.0, 26.0, 23.0)
	# The procedural night scene already places the ground baseline at cy + 67.
	# Rest the removed cap just beyond the bottle's right edge on that baseline.
	var resting_cap := Rect2(cx + 49.0, cy + 55.0, 26.0, 12.0)
	var open_fraction := _bottle_cap_open_fraction_at(elapsed_seconds)
	return Rect2(
		closed_cap.position.lerp(resting_cap.position, open_fraction),
		closed_cap.size.lerp(resting_cap.size, open_fraction))


func _green_drop_reveal_fraction_at(elapsed_seconds: float) -> float:
	# Keep the single drop concealed until the cap has finished lifting.
	return smoothstep(BOTTLE_CAP_OPEN_SECONDS,
		BOTTLE_CAP_OPEN_SECONDS + GREEN_DROP_REVEAL_SECONDS, maxf(elapsed_seconds, 0.0))


func _build_ui() -> void:
	_caption_backplate = Panel.new()
	_caption_backplate.name = "CaptionBackplate"
	_caption_backplate.position = A01_CAPTION_RECT.position if _a01_trial_active else Vector2(320, 78)
	_caption_backplate.size = A01_CAPTION_RECT.size if _a01_trial_active else Vector2(300, 216)
	_caption_backplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption_backplate.focus_mode = Control.FOCUS_NONE
	_caption_backplate.visible = _a01_trial_active
	add_child(_caption_backplate)
	_inspect_backplate = Panel.new()
	_inspect_backplate.name = "InspectBackplate"
	_inspect_backplate.position = A01_INSPECT_RECT.position
	_inspect_backplate.size = A01_INSPECT_RECT.size
	_inspect_backplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inspect_backplate.focus_mode = Control.FOCUS_NONE
	_inspect_backplate.visible = false
	add_child(_inspect_backplate)
	var title_position := Vector2(21.25, 11.875) if _a01_trial_active else Vector2(22, 14)
	var title_size := Vector2(330, 28) if _a01_trial_active else Vector2(594, 36)
	var title_font_size := 16 if _a01_trial_active else 22
	_title = _label("Title", "", title_position, title_size, title_font_size)
	register_accessible_caption(_title, title_font_size, Color("f4ead4"))
	var source_position := Vector2(23.125, 40) if _a01_trial_active else Vector2(24, 50)
	var source_size := Vector2(300, 20) if _a01_trial_active else Vector2(590, 22)
	_source = _label("Source", "", source_position, source_size, 13)
	_source.add_theme_color_override("font_color", Color("a7bdc4"))
	register_accessible_caption(_source, 13, Color("a7bdc4"))
	if _a01_trial_active:
		_beat_counter = _label("BeatCounter", "", Vector2(548, 10), Vector2(80, 24), 12)
		_beat_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_beat_counter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_beat_counter.autowrap_mode = TextServer.AUTOWRAP_OFF
		_beat_counter.add_theme_color_override("font_color", Color("c8b98e"))
		register_accessible_caption(_beat_counter, 12, Color("c8b98e"))
	var story_position := Vector2(41.25, 258.25) if _a01_trial_active else Vector2(326, 86)
	var story_size := Vector2(552.5, 50) if _a01_trial_active else Vector2(292, 112)
	_story = _label("Story", "", story_position, story_size, 13)
	register_accessible_caption(_story, 13, InkUi.INK if InkUi.enabled() else Color("f3eddc"))
	var detail_position := Vector2(42, 260) if _a01_trial_active else Vector2(326, 203)
	var detail_size := Vector2(556, 44) if _a01_trial_active else Vector2(292, 58)
	var detail_font_size := 13 if _a01_trial_active else 15
	_detail = _label("Detail", "", detail_position, detail_size, detail_font_size)
	_detail.add_theme_color_override("font_color", Color("c8d6d0"))
	_detail.visible = not _a01_trial_active
	register_accessible_caption(_detail, detail_font_size, Color("c8d6d0"))
	var status_position := Vector2(350, 38) if _a01_trial_active else Vector2(326, 266)
	var status_size := Vector2(270, 20) if _a01_trial_active else Vector2(292, 24)
	_fallback_status = _label("FallbackStatus", "", status_position, status_size, 12)
	_fallback_status.add_theme_color_override("font_color", Color("d4b982"))

	var secondary_font_size := 13 if _a01_trial_active else 15
	var inspect_position := Vector2(27.5, 316.875) if _a01_trial_active else Vector2(20, 307)
	var inspect_size := Vector2(103.125, 32.5) if _a01_trial_active else Vector2(105, 39)
	_inspect_button = _button("Inspect", "查看线索", inspect_position, inspect_size, secondary_font_size, _a01_trial_active)
	_inspect_button.pressed.connect(_inspect)
	var sound_position := Vector2(136.25, 316.875) if _a01_trial_active else Vector2(132, 307)
	var sound_size := Vector2(110.625, 32.5) if _a01_trial_active else Vector2(116, 39)
	_sound_button = _button("Sound", "声音：开", sound_position, sound_size, secondary_font_size, _a01_trial_active)
	_sound_button.pressed.connect(_toggle_sound)
	var next_position := Vector2(393.75, 314.375) if _a01_trial_active else Vector2(378, 307)
	var next_size := Vector2(127.5, 36.875) if _a01_trial_active else Vector2(112, 39)
	var next_font_size := 16 if _a01_trial_active else 15
	_next_button = _button("Next", "下一段", next_position, next_size, next_font_size, _a01_trial_active)
	_next_button.pressed.connect(_advance)
	var skip_position := Vector2(528.75, 316.875) if _a01_trial_active else Vector2(497, 307)
	var skip_size := Vector2(85, 32.5) if _a01_trial_active else Vector2(121, 39)
	var skip_font_size := 14 if _a01_trial_active else 15
	_skip_button = _button("Skip", "跳过", skip_position, skip_size, skip_font_size, _a01_trial_active)
	_skip_button.pressed.connect(skip_stage)
	_next_button.grab_focus()
	var saved_text_scale := 1.0
	var saved_high_contrast := false
	if Globals.user_prefs != null:
		saved_text_scale = Globals.user_prefs.ui_text_scale
		saved_high_contrast = Globals.user_prefs.high_contrast_ui
	_apply_paper_controls(saved_text_scale, saved_high_contrast)

	_sound = AudioStreamPlayer.new()
	_sound.name = "ProceduralScore"
	_sound.process_mode = Node.PROCESS_MODE_ALWAYS
	_sound.volume_db = -25.0
	_sound.stream = _make_local_score(motif_sample_rate)
	add_child(_sound)
	if not _has_any_audio():
		_sound_button.text = "声音不可用"
		_sound_button.disabled = true

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
	_paper_high_contrast = high_contrast
	super.apply_accessibility_preferences(text_scale, high_contrast)
	_apply_paper_controls(text_scale, high_contrast)
	queue_redraw()

func _apply_paper_controls(text_scale: float = 1.0, high_contrast: bool = false) -> void:
	_paper_high_contrast = high_contrast
	if is_instance_valid(_caption_backplate):
		_caption_backplate.visible = _a01_trial_active or (performance_key == "night" and high_contrast)
		var backplate_style: StyleBox
		if high_contrast:
			var high_contrast_style := StyleBoxFlat.new()
			high_contrast_style.bg_color = Color.BLACK
			high_contrast_style.border_color = Color.WHITE
			high_contrast_style.set_border_width_all(2)
			backplate_style = high_contrast_style
		elif InkUi.enabled():
			backplate_style = InkUi.panel(true)
		else:
			var native_style := StyleBoxFlat.new()
			native_style.bg_color = Color("202a2d")
			native_style.border_color = Color("596c68")
			native_style.set_border_width_all(1)
			backplate_style = native_style
		_caption_backplate.add_theme_stylebox_override("panel", backplate_style)
	if is_instance_valid(_inspect_backplate):
		_inspect_backplate.visible = _a01_trial_active and _showing_detail
		var inspect_style: StyleBox = _caption_backplate.get_theme_stylebox("panel")
		if inspect_style != null:
			_inspect_backplate.add_theme_stylebox_override("panel", inspect_style)
	if is_instance_valid(_detail) and InkUi.enabled():
		_detail.add_theme_color_override("font_color", Color.WHITE if high_contrast else InkUi.INK)
	if is_instance_valid(_fallback_status):
		_fallback_status.add_theme_color_override("font_color", Color.WHITE if high_contrast else Color("d4b982"))
	var scale_factor := clampf(text_scale, 0.9, 1.4)
	for button: Button in [_inspect_button, _sound_button, _next_button, _skip_button]:
		if not is_instance_valid(button):
			continue
		var base_font_size := int(button.get_meta("bottle_base_font_size", 15))
		button.add_theme_font_size_override("font_size", maxi(1, roundi(float(base_font_size) * scale_factor)))
		if not _a01_trial_active:
			if InkUi.enabled() and not high_contrast:
				InkUi.apply_button(button)
			elif InkUi.enabled() and high_contrast:
				for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
					button.remove_theme_stylebox_override(style_name)
				for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
					button.remove_theme_color_override(color_name)
			continue
		if InkUi.enabled() and not high_contrast:
			InkUi.apply_button(button, bool(button.get_meta("bottle_compact_paper_button", false)))
		elif InkUi.enabled() and high_contrast:
			for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.remove_theme_stylebox_override(style_name)
			for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
				button.remove_theme_color_override(color_name)

func _label(node_name: String, content: String, at: Vector2, dimensions: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.position = at
	label.size = dimensions
	label.text = content
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("f4ead4"))
	add_child(label)
	return label

func _button(node_name: String, content: String, at: Vector2, dimensions: Vector2,
		base_font_size: int = 15, compact_paper_button: bool = false) -> Button:
	var button := Button.new()
	button.name = node_name
	button.position = at
	button.size = dimensions
	button.text = content
	button.add_theme_font_size_override("font_size", base_font_size)
	button.set_meta("bottle_base_font_size", base_font_size)
	button.set_meta("bottle_compact_paper_button", compact_paper_button)
	add_child(button)
	return button

func _make_local_score(sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000:
		return null
	var frame_count := sample_rate * 5
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	var night_score := performance_key == "night"
	for frame in range(frame_count):
		var t := float(frame) / float(sample_rate)
		var envelope := 0.52 + 0.11 * cos(TAU * t / 5.0)
		var low_hz := 146.83 if night_score else 174.61
		var high_hz := 220.0 if night_score else 261.63
		var wave := (sin(TAU * low_hz * t) * 0.10 + sin(TAU * high_hz * t) * 0.045) * envelope
		pcm.encode_s16(frame * 2, int(clamp(wave, -0.8, 0.8) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frame_count
	stream.data = pcm
	return stream

func _start_sound() -> void:
	if is_instance_valid(_sound) and _sound.stream != null:
		if not _sound.playing:
			_sound.play()
		_sound.stream_paused = not _sound_enabled
	_set_bottle_cue_players_paused(not _sound_enabled)
	_refresh_status()

func _stop_sound() -> void:
	if is_instance_valid(_sound) and _sound.playing:
		_sound.stop()
	_drop_cue_cancelled = true
	_stop_active_bottle_cue_players()

func _toggle_sound() -> void:
	if state != "playing" or not _has_any_audio():
		return
	_sound_enabled = not _sound_enabled
	if is_instance_valid(_sound) and _sound.stream != null:
		_sound.stream_paused = not _sound_enabled
	if not _sound_enabled:
		# Stage pause preserves the current playback position; an explicit user mute
		# stops one-shot tails so re-enabling audio never replays an expired cue.
		_stop_active_bottle_cue_players()
	_sound_button.text = "声音：开" if _sound_enabled else "声音：静音"

func _has_any_audio() -> bool:
	return (is_instance_valid(_sound) and _sound.stream != null) or not _bottle_cue_players.is_empty()

func _set_bottle_cue_players_paused(paused: bool) -> void:
	for player_value in _bottle_cue_players.values():
		var player := player_value as AudioStreamPlayer
		if is_instance_valid(player) and player.stream != null:
			player.stream_paused = paused

func _stop_active_bottle_cue_players() -> void:
	for player_value in _bottle_cue_players.values():
		var player := player_value as AudioStreamPlayer
		if is_instance_valid(player) and player.stream != null:
			player.stop()

func _enter_current_beat_audio() -> void:
	if state != "playing" or performance_key != "night" or _current_visual() != "opened_green_drop" or _cap_cue_consumed:
		return
	_cap_cue_consumed = true
	_play_bottle_cue("cap")

func _check_drop_cue_threshold(visual: String, previous_time: float, current_time: float) -> void:
	if state != "playing" or performance_key != "night" or visual != "opened_green_drop" \
		or _drop_cue_consumed or _drop_cue_cancelled:
		return
	if previous_time < BOTTLE_CAP_OPEN_SECONDS and current_time >= BOTTLE_CAP_OPEN_SECONDS:
		_drop_cue_consumed = true
		_play_bottle_cue("drop")

func _play_bottle_cue(cue_name: String) -> void:
	if not _sound_enabled or not _bottle_cue_audio_enabled or state != "playing":
		return
	var player := _bottle_cue_players.get(cue_name) as AudioStreamPlayer
	if not is_instance_valid(player) or player.stream == null or player.playing:
		return
	player.stream_paused = false
	player.play()
	print("FRM_NPS_EU02_BOTTLE_CUE_PLAY cue=%s motion_time=%.3f" % [cue_name, _motion_time])

func _inspect() -> void:
	if state != "playing":
		return
	var beat := _current_beat()
	if _a01_trial_active and _showing_detail:
		_showing_detail = false
	else:
		_detail_text = str(beat.get("detail", ""))
		_detail.text = _detail_text
		var inspection_cue := str(beat.get("inspection_cue_id", str(beat.get("cue_id", "")) + "_inspected"))
		if not inspection_cue.is_empty():
			cue_reached.emit(inspection_cue, token)
		if _a01_trial_active:
			_showing_detail = true
	_update_caption_view()

func _advance() -> void:
	if state != "playing":
		return
	if _beat >= _beats().size() - 1:
		finish_stage("completed")
		return
	_beat += 1
	_motion_time = 0.0
	_detail_text = ""
	_showing_detail = false
	_refresh()
	_animate_beat_entry()
	_enter_current_beat_audio()
	_emit_current_cue()

func _animate_beat_entry() -> void:
	if is_instance_valid(_beat_transition):
		_beat_transition.kill()
	for label in [_title, _story, _detail]:
		label.modulate.a = 0.0
	_beat_transition = create_tween()
	_beat_transition.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_beat_transition.tween_property(_title, "modulate:a", 1.0, 0.16)
	_beat_transition.parallel().tween_property(_story, "modulate:a", 1.0, 0.32)
	_beat_transition.parallel().tween_property(_detail, "modulate:a", 1.0, 0.38)

func _emit_current_cue() -> void:
	var cue := str(_current_beat().get("cue_id", ""))
	if not cue.is_empty():
		cue_reached.emit(cue, token)

func _current_visual() -> String:
	return str(_current_beat().get("visual", "sealed_surface"))

func _current_beat() -> Dictionary:
	var beats := _beats()
	if beats.is_empty():
		return {}
	return beats[clampi(_beat, 0, beats.size() - 1)] as Dictionary

func _beats() -> Array:
	var value: Variant = _event_data.get("beats", [])
	return value if value is Array else []

func _refresh() -> void:
	if _title == null:
		return
	var beat := _current_beat()
	var display_title := str(beat.get("title", "小瓶"))
	var chapter_separator := display_title.find("｜")
	if display_title.begins_with("CH") and chapter_separator >= 0:
		display_title = display_title.substr(chapter_separator + 1)
	_title.text = display_title
	_source.text = "夜观小瓶" if performance_key == "night" else "小瓶初探"
	_story.text = str(beat.get("body", "小瓶仍然密封。"))
	_detail.text = _detail_text
	if is_instance_valid(_beat_counter):
		_beat_counter.text = "%02d/%02d" % [_beat + 1, _beats().size()]
	_update_caption_view()
	_next_button.text = "结束演出" if _beat >= _beats().size() - 1 else "下一段"
	var controls_paused := state == "paused"
	if is_instance_valid(_inspect_button):
		_inspect_button.disabled = controls_paused
	if is_instance_valid(_sound_button):
		_sound_button.disabled = controls_paused or not _has_any_audio()
	if is_instance_valid(_next_button):
		_next_button.disabled = controls_paused
	if is_instance_valid(_skip_button):
		_skip_button.disabled = controls_paused
	_refresh_status()
	queue_redraw()

func _update_caption_view() -> void:
	if _a01_trial_active:
		if is_instance_valid(_story):
			_story.position = A01_CAPTION_RECT.position + Vector2(15.0, -1.5) if not _showing_detail else A01_INSPECT_RECT.position + Vector2(12.0, 8.0)
			_story.size = Vector2(552.5, 49.0) if not _showing_detail else Vector2(556.0, 72.0)
			_story.visible = true
			if _showing_detail:
				_story.remove_theme_constant_override("line_spacing")
			else:
				_story.add_theme_constant_override("line_spacing", A01_CAPTION_LINE_SPACING)
		if is_instance_valid(_detail):
			_detail.position = A01_INSPECT_RECT.position + Vector2(12.0, 82.0)
			_detail.size = Vector2(556.0, 54.0)
			_detail.visible = _showing_detail and not _detail_text.is_empty()
		if is_instance_valid(_caption_backplate):
			_caption_backplate.visible = not _showing_detail
		if is_instance_valid(_inspect_backplate):
			_inspect_backplate.visible = _showing_detail
		if is_instance_valid(_inspect_button):
			_inspect_button.text = "收起线索" if _showing_detail else "查看线索"
	else:
		if is_instance_valid(_story):
			_story.visible = true
		if is_instance_valid(_detail):
			_detail.visible = true
		if is_instance_valid(_inspect_button):
			_inspect_button.text = "查看线索"

func _refresh_status() -> void:
	if _fallback_status == null:
		return
	var labels: Array[String] = []
	if _using_fallback_data:
		labels.append("本地备援字幕与矢量画面已启用")
	if not is_instance_valid(_sound) or _sound.stream == null:
		labels.append("配乐不可用；静音仍可继续")
	_fallback_status.text = " · ".join(labels)
	_fallback_status.visible = not labels.is_empty()

func _draw_bottle(opened: bool, luminous_glyphs: bool, show_mouth_glow: bool,
		center: Vector2 = Vector2(164, 188), scale_factor: float = 1.0, rotation: float = 0.0) -> void:
	var cx := 164.0
	var cy := 188.0
	var transform_origin := center - Vector2(cx, cy).rotated(rotation) * scale_factor
	draw_set_transform(transform_origin, rotation, Vector2.ONE * scale_factor)
	var body := PackedVector2Array([
		Vector2(cx - 27, cy - 63), Vector2(cx - 43, cy - 44), Vector2(cx - 48, cy - 31),
		Vector2(cx - 48, cy + 45), Vector2(cx - 39, cy + 62), Vector2(cx + 39, cy + 62),
		Vector2(cx + 48, cy + 45), Vector2(cx + 48, cy - 31), Vector2(cx + 43, cy - 44),
		Vector2(cx + 27, cy - 63), Vector2(cx - 27, cy - 63)
	])
	draw_colored_polygon(body, Color("78977f"))
	draw_polyline(body, Color("d4d6bb"), 2.0, true)
	if opened:
		var cap := _bottle_cap_rect_at(_motion_time, cx, cy)
		draw_rect(cap, Color("597763"))
		draw_rect(cap, Color("d4d6bb"), false, 1.5)
		var open_fraction := _bottle_cap_open_fraction_at(_motion_time)
		if open_fraction > 0.0 and open_fraction < 1.0:
			draw_line(Vector2(cx + 13, cy - 72), Vector2(cx + 22, cy - 82), Color("d4d6bb", 0.62), 1.0)
	else:
		draw_rect(Rect2(cx - 13, cy - 82, 26, 23), Color("597763"))
		draw_rect(Rect2(cx - 13, cy - 82, 26, 23), Color("d4d6bb"), false, 2.0)
		draw_line(Vector2(cx - 10, cy - 75), Vector2(cx + 10, cy - 75), Color("d4d6bb"), 1.2)
	# Raised leaf shapes are a visual cue, not a claim about the item's function.
	var leaf_color := Color("315942")
	draw_colored_polygon(PackedVector2Array([Vector2(cx - 34, cy - 17), Vector2(cx - 13, cy - 34), Vector2(cx - 8, cy - 13), Vector2(cx - 26, cy - 8)]), leaf_color)
	draw_line(Vector2(cx - 32, cy - 15), Vector2(cx - 12, cy - 31), Color("9eb78c"), 1.3)
	draw_colored_polygon(PackedVector2Array([Vector2(cx + 35, cy + 6), Vector2(cx + 14, cy - 7), Vector2(cx + 12, cy + 14), Vector2(cx + 31, cy + 20)]), leaf_color)
	draw_line(Vector2(cx + 33, cy + 8), Vector2(cx + 15, cy - 4), Color("9eb78c"), 1.3)
	draw_line(Vector2(cx - 1, cy - 2), Vector2(cx + 22, cy - 22), leaf_color, 3.0)
	draw_line(Vector2(cx + 1, cy - 1), Vector2(cx + 25, cy - 22), Color("9eb78c"), 1.2)
	draw_line(Vector2(cx - 34, cy + 38), Vector2(cx + 31, cy + 38), Color("90ab91"), 1.0)
	if show_mouth_glow:
		_draw_green_mouth_glow(Vector2(cx, cy - 68))
	if luminous_glyphs:
		_draw_glyphs(true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _green_mouth_glow_alpha_at(elapsed_seconds: float) -> float:
	var glow_start := BOTTLE_CAP_OPEN_SECONDS + 0.08
	var glow_fade_in_end := glow_start + 0.08
	var glow_fade_out_start := BOTTLE_CAP_OPEN_SECONDS + 0.30
	var glow_end := BOTTLE_CAP_OPEN_SECONDS + 0.40
	return smoothstep(glow_start, glow_fade_in_end, maxf(elapsed_seconds, 0.0)) \
		* (1.0 - smoothstep(glow_fade_out_start, glow_end, maxf(elapsed_seconds, 0.0)))

func _night_timeline_alpha_at(visual: String, elapsed_seconds: float) -> float:
	if visual != "opened_green_drop":
		return 1.0
	var fade := smoothstep(BOTTLE_CAP_OPEN_SECONDS, BOTTLE_CAP_OPEN_SECONDS + 0.4, maxf(elapsed_seconds, 0.0))
	return lerpf(1.0, 0.38, fade)

func _draw_green_mouth_glow(mouth_center: Vector2) -> void:
	var glow_alpha := _green_mouth_glow_alpha_at(_motion_time)
	if glow_alpha <= 0.0:
		return
	var pulse := 0.82 + 0.18 * sin(_motion_time * 2.4)
	# The source mouth is opaque, so this transient diffuse cue never claims a visible liquid silhouette.
	draw_circle(mouth_center, 14.0 * pulse, Color(0.25, 0.86, 0.46, 0.045 * glow_alpha))
	draw_circle(mouth_center, 7.0 * pulse, Color(0.25, 0.86, 0.46, 0.085 * glow_alpha))

func _draw_hands() -> void:
	var motion := sin(_motion_time * 2.0) * 3.0
	draw_rect(Rect2(29, 177 + motion, 45, 25), Color("755c4d"))
	draw_rect(Rect2(253, 177 - motion, 42, 25), Color("65745c"))
	for offset in range(3):
		draw_line(Vector2(72, 181 + offset * 5 + motion), Vector2(113, 169 + offset * 5), Color("c9a483"), 3.0)
		draw_line(Vector2(252, 181 + offset * 5 - motion), Vector2(214, 169 + offset * 5), Color("c9a483"), 3.0)

func _draw_hammer() -> void:
	var strike := _hammer_strike_at(_motion_time)
	var impact := float(strike["impact"])
	var head: Vector2 = strike["head"]
	var handle_start := Vector2(head.x + 48.0, head.y - 61.0)
	draw_line(handle_start, head, Color("936f4f"), 8.0)
	draw_line(handle_start + Vector2(-2, 0), head + Vector2(-2, 0), Color("c7a778"), 1.0)
	draw_rect(Rect2(head.x - 18, head.y - 9, 36, 18), Color("737f80"))
	draw_rect(Rect2(head.x - 18, head.y - 9, 36, 18), Color("aab8b5"), false, 1.0)
	if impact > 0.94:
		var contact := _hammer_bottle_belly_contact()
		for ray in range(3):
			var offset := Vector2(-4.0 + float(ray) * 4.0, -5.0 - float(ray % 2) * 3.0)
			draw_line(contact + offset, contact + offset + Vector2(-3, -5),
				Color("e5d8b8", 0.48 + 0.14 * float(strike["blow"])), 1.2)


func _hammer_head_center_at(elapsed_seconds: float) -> Vector2:
	return _hammer_strike_at(elapsed_seconds)["head"]


func _hammer_strike_at(elapsed_seconds: float) -> Dictionary:
	# Three source-faithful blows: a light tap, then higher and faster swings.
	var starts := [0.0, 1.0, 1.78]
	var durations := [1.0, 0.78, 0.56]
	var raised := [Vector2(210, 131), Vector2(222, 115), Vector2(236, 97)]
	var elapsed := maxf(elapsed_seconds, 0.0)
	for index in range(starts.size()):
		if elapsed < starts[index] + durations[index]:
			var phase: float = (elapsed - starts[index]) / durations[index]
			var impact := sin(phase * PI)
			return {"head": raised[index].lerp(Vector2(172, 172), impact),
				"impact": impact, "blow": index + 1}
	return {"head": raised[2], "impact": 0.0, "blow": 0}


func _hammer_bottle_belly_contact() -> Vector2:
	return Vector2(170, 181)


func _hammer_embed_fraction_at(elapsed_seconds: float) -> float:
	return smoothstep(2.02, 2.38, maxf(elapsed_seconds, 0.0))


func _draw_hammer_surface() -> void:
	# The broken-brick support makes the narrated test setup visible without implying damage.
	draw_colored_polygon(PackedVector2Array([
		Vector2(70, 257), Vector2(83, 245), Vector2(139, 247), Vector2(150, 257),
		Vector2(145, 275), Vector2(74, 275)
	]), Color("665241"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(151, 256), Vector2(163, 244), Vector2(222, 247), Vector2(231, 258),
		Vector2(225, 275), Vector2(151, 275)
	]), Color("75604a"))
	draw_line(Vector2(83, 257), Vector2(140, 257), Color("aa8e69", 0.72), 1.0)
	draw_line(Vector2(166, 258), Vector2(222, 258), Color("b49a72", 0.7), 1.0)


func _draw_hammer_brick_foreground(embed_fraction: float) -> void:
	if embed_fraction <= 0.0:
		return
	# The final blow presses the intact lower half behind the chipped brick face.
	var lip_y := lerpf(255.0, 245.0, embed_fraction)
	draw_colored_polygon(PackedVector2Array([
		Vector2(110, lip_y + 9), Vector2(130, lip_y + 3), Vector2(151, lip_y + 6),
		Vector2(170, lip_y), Vector2(189, lip_y + 5), Vector2(216, lip_y + 2),
		Vector2(229, lip_y + 10), Vector2(225, 276), Vector2(110, 276)
	]), Color("75604a"))
	draw_line(Vector2(130, lip_y + 3), Vector2(151, lip_y + 6), Color("b49a72", 0.75), 1.0)
	draw_line(Vector2(189, lip_y + 5), Vector2(216, lip_y + 2), Color("b49a72", 0.75), 1.0)

func _draw_pouch() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(112, 126), Vector2(210, 126), Vector2(222, 220), Vector2(198, 256), Vector2(123, 256), Vector2(99, 220)]), Color("76533d"))
	draw_polyline(PackedVector2Array([Vector2(112, 126), Vector2(210, 126), Vector2(222, 220), Vector2(198, 256), Vector2(123, 256), Vector2(99, 220), Vector2(112, 126)]), Color("c3a37b"), 2.0, true)
	draw_line(Vector2(112, 139), Vector2(210, 139), Color("d5ba87"), 3.0)

func _draw_white_light(indoor: bool, opacity: float = 1.0) -> void:
	if opacity <= 0.0:
		return
	var count := _night_light_stream_count(indoor, _motion_time)
	if indoor:
		# A cool, narrow spill makes the skylight-to-bottle path readable in the opening shot.
		var intro_reveal := clampf(_motion_time / 0.65, 0.0, 1.0)
		intro_reveal = intro_reveal * intro_reveal * (3.0 - 2.0 * intro_reveal)
		var beam_alpha := (0.055 + 0.012 * sin(_motion_time * 1.8)) * intro_reveal * opacity
		draw_colored_polygon(PackedVector2Array([
			Vector2(112, 106), Vector2(208, 106), Vector2(184, 145),
			Vector2(164, 153), Vector2(144, 145)
		]), Color(0.72, 0.83, 0.98, beam_alpha))
	for i in range(count):
		var start := Vector2.ZERO
		if indoor:
			start = Vector2(124.0 + float(i) * 20.0, 84.0)
		elif i < 8:
			# Revealing the next night never moves an already visible strand.
			start = Vector2(OUTDOOR_LIGHT_START_X[i], 89.0 + float(i % 3) * 9.0)
		elif i == 8:
			start = Vector2(24.0, 172.0)
		else:
			start = Vector2(301.0, 172.0)
		var target := Vector2(164.0 + float((i % 4) - 2) * 12.0, 163.0 if indoor else 143.0)
		draw_line(start, target, Color(0.82, 0.91, 1.0, 0.20 * opacity), 1.0)
		for dot_index in range(4):
			var phase := fposmod(_motion_time * 0.46 + float(i) * 0.13 + float(dot_index) * 0.24, 1.0)
			var point := start.lerp(target, phase)
			var alpha := 0.5 + 0.35 * sin((_motion_time + float(i + dot_index)) * 2.0)
			if indoor:
				draw_circle(point, 4.0, Color(0.82, 0.91, 1.0, alpha * 0.12 * opacity))
				draw_circle(point, 2.2, Color(0.95, 0.98, 1.0, alpha * opacity))
			else:
				draw_circle(point, 1.8, Color(0.91, 0.95, 1.0, alpha * opacity))
	var glow_radius := 13.0 if indoor else 24.0
	var glow_alpha := 0.085 if indoor else 0.105
	var glow_pulse := 1.0 + 0.06 * sin(_motion_time * 2.1)
	var glow_center := Vector2(164, 163 if indoor else 143)
	draw_circle(glow_center, glow_radius * glow_pulse,
		Color(0.82, 0.93, 1.0, glow_alpha * opacity))
	draw_circle(glow_center, glow_radius * 0.44 * glow_pulse,
		Color(0.91, 0.97, 1.0, glow_alpha * 1.8 * opacity))


func _night_ground_bounce_strength(elapsed: float) -> float:
	var second_night := clampf((elapsed - 0.7) / 0.5, 0.0, 1.0)
	var third_night := clampf((elapsed - 1.4) / 0.5, 0.0, 1.0)
	second_night = second_night * second_night * (3.0 - 2.0 * second_night)
	third_night = third_night * third_night * (3.0 - 2.0 * third_night)
	return second_night * 0.07 + third_night * 0.09

func _draw_night_ground_bounce() -> void:
	var strength := _night_ground_bounce_strength(_motion_time)
	if strength <= 0.0:
		return
	draw_set_transform(Vector2(164.0, 255.0), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, 38.0, Color(0.76, 0.86, 0.91, strength * 0.72))
	draw_circle(Vector2.ZERO, 21.0, Color(0.88, 0.94, 0.95, strength * 0.88))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_night_environment(indoor: bool, opacity: float = 1.0) -> void:
	if opacity <= 0.0:
		return
	if indoor:
		# Keep the existing transition opacity while giving the skylight a room.
		draw_colored_polygon(PackedVector2Array([
			Vector2(20, 78), Vector2(305, 78), Vector2(305, 114),
			Vector2(236, 105), Vector2(87, 105), Vector2(20, 129)
		]), Color("26353a", 0.92 * opacity))
		draw_rect(Rect2(108, 78, 104, 30), Color("17252c", 0.98 * opacity))
		draw_rect(Rect2(108, 78, 104, 30), Color("758a89", 0.82 * opacity), false, 2.0)
		draw_line(Vector2(160, 79), Vector2(160, 105), Color("607878", 0.76 * opacity), 1.5)
		draw_line(Vector2(109, 105), Vector2(211, 105), Color("788783", 0.64 * opacity), 1.5)
		draw_line(Vector2(26, 132), Vector2(26, 247), Color("53605d", 0.48 * opacity), 1.4)
		draw_line(Vector2(299, 119), Vector2(299, 247), Color("53605d", 0.48 * opacity), 1.4)
		draw_colored_polygon(PackedVector2Array([
			Vector2(20, 246), Vector2(305, 239), Vector2(305, 294), Vector2(20, 294)
		]), Color("151e23", 0.62 * opacity))
		draw_line(Vector2(24, 246), Vector2(301, 239), Color("68726b", 0.42 * opacity), 1.2)
		return
	# The moon, low ridge and open ground replace the indoor enclosure.
	draw_circle(Vector2(270, 105), 13.0, Color("dce7d9", 0.88 * opacity))
	draw_circle(Vector2(277, 100), 12.0, Color("202a2d", opacity))
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 184), Vector2(58, 174), Vector2(91, 180), Vector2(133, 164),
		Vector2(169, 177), Vector2(213, 160), Vector2(256, 175), Vector2(305, 165),
		Vector2(305, 294), Vector2(20, 294)
	]), Color("26383a", 0.88 * opacity))
	draw_polyline(PackedVector2Array([
		Vector2(20, 184), Vector2(58, 174), Vector2(91, 180), Vector2(133, 164),
		Vector2(169, 177), Vector2(213, 160), Vector2(256, 175), Vector2(305, 165)
	]), Color("84908a", 0.58 * opacity), 1.4)
	draw_colored_polygon(PackedVector2Array([
		Vector2(20, 226), Vector2(89, 219), Vector2(157, 228),
		Vector2(235, 216), Vector2(305, 223), Vector2(305, 294), Vector2(20, 294)
	]), Color("172327", 0.78 * opacity))
	draw_line(Vector2(20, 225), Vector2(305, 223), Color("77847d", 0.38 * opacity), 1.0)


func _draw_night_timeline(visual: String) -> void:
	if performance_key != "night":
		return
	var night_count := _night_mark_count_at(visual, _motion_time)
	if night_count <= 0:
		return
	var opacity := _night_timeline_alpha_at(visual, _motion_time)
	var timeline_y := 240.0 if _a01_trial_active else 265.0
	var first_x := 309.0 if _a01_trial_active else 81.0
	var spacing := 7.4 if _a01_trial_active else 25.0
	var label_x := 267.0 if _a01_trial_active else 31.0
	draw_string(ThemeDB.fallback_font, Vector2(label_x, timeline_y + 3.0), "夜次", HORIZONTAL_ALIGNMENT_LEFT, 34, 10, Color("b6c9d2", opacity))
	draw_line(Vector2(first_x, timeline_y), Vector2(first_x + spacing * (NIGHT_MARK_COUNT - 1), timeline_y), Color("87959a", 0.42 * opacity), 1.0)
	for index in range(NIGHT_MARK_COUNT):
		var point := Vector2(first_x + spacing * float(index), timeline_y)
		if index < night_count:
			var alpha := 0.82
			if visual == "night_outdoor" and index == night_count - 1:
				alpha = 0.55 + 0.4 * absf(sin(_motion_time * 3.2))
			var halo_radius := 2.5 if _a01_trial_active else 4.0
			var dot_radius := 1.3 if _a01_trial_active else 2.1
			draw_circle(point, halo_radius, Color(0.72, 0.87, 1.0, alpha * opacity * 0.22))
			draw_circle(point, dot_radius, Color(0.86, 0.94, 1.0, alpha * opacity))
		else:
			draw_circle(point, 1.1 if _a01_trial_active else 1.4, Color("89969a", 0.62 * opacity))

func _draw_glyphs(glowing: bool, alpha_scale: float = 1.0) -> void:
	var alpha := (0.88 if glowing else 0.68) * alpha_scale
	var color := Color(0.97, 0.76, 0.37, alpha)
	if glowing:
		color.a *= 0.45 + 0.45 * abs(sin(_motion_time * 4.0))
	# Abstract marks deliberately do not transcribe or guess the unknown characters.
	for i in range(3):
		var x := 145.0 + float(i) * 13.0
		var y := 158.0 + float((i % 2) * 4)
		draw_line(Vector2(x, y), Vector2(x + 3, y + 10), color, 1.8)
		draw_line(Vector2(x + 3, y + 10), Vector2(x - 1, y + 16), color, 1.8)
		draw_line(Vector2(x - 1, y + 16), Vector2(x + 5, y + 21), color, 1.8)

func _draw_night_background(indoor: bool, opacity: float = 1.0) -> void:
	var texture := _trial_night_indoor if indoor else _trial_night_outdoor
	if texture == null:
		_draw_night_environment(indoor, opacity)
		return
	draw_texture_rect(texture, Rect2(20, 78, 285, 216), false, Color(1.0, 1.0, 1.0, opacity))

func _can_draw_sealed_object_trial(visual: String) -> bool:
	# DOT's runtime subset authorizes this object only for the first sealed cue.
	return performance_key == "sealed" and visual == "sealed_surface" and _trial_sealed_object != null

func _can_draw_closed_night_trial(visual: String) -> bool:
	# Separate later contract: PR96 4865bde4, night-bottle-closed-dot01/Usage.md;
	# WEB-ART confirmation 1792870651.213599. Same pixels, closed night cues only.
	return performance_key == "night" and visual in ["night_indoor", "night_outdoor", "unknown_glyphs"] and _trial_sealed_object != null

func _a01_cap_offset_at(elapsed_seconds: float) -> Vector2:
	var elapsed := maxf(elapsed_seconds, 0.0)
	if elapsed < 0.1:
		return Vector2(0.0, -35.0) * smoothstep(0.0, 0.1, elapsed)
	if elapsed < 0.26:
		return Vector2(0.0, -35.0) + Vector2(172.0, 0.0) * smoothstep(0.1, 0.26, elapsed)
	if elapsed < BOTTLE_CAP_OPEN_SECONDS:
		return Vector2(172.0, -35.0) + Vector2(0.0, 236.0) * smoothstep(0.26, BOTTLE_CAP_OPEN_SECONDS, elapsed)
	return Vector2(172.0, 201.0)

func _a01_glyph_flash_alpha_at(elapsed_seconds: float) -> float:
	var elapsed := maxf(elapsed_seconds, 0.0)
	if elapsed >= A01_GLYPH_FLASH_SECONDS:
		return 0.0
	var fade_in := smoothstep(0.08, 0.32, elapsed)
	var fade_out := 1.0 - smoothstep(1.25, A01_GLYPH_FLASH_SECONDS, elapsed)
	var shimmer := 0.76 + 0.24 * absf(sin(elapsed * 6.0))
	return fade_in * fade_out * shimmer

func _draw_a01_glyphs() -> void:
	var alpha := _a01_glyph_flash_alpha_at(_motion_time)
	if alpha <= 0.0:
		return
	var target := Vector2(500.0, 264.0) / 1.6
	var glyph_scale := 0.65
	var glyph_origin := target - Vector2(145.0, 158.0) * glyph_scale
	draw_set_transform(glyph_origin, 0.0, Vector2.ONE * glyph_scale)
	_draw_glyphs(true, alpha)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_a01_background(indoor_weight: float, outdoor_weight: float) -> void:
	var full_rect := Rect2(Vector2.ZERO, size)
	# The Stage is layered over the live map UI; establish an opaque base before
	# the low-contrast, same-source extension so no HUD or terrain shows through.
	draw_rect(full_rect, A01_BACKDROP_BASE_COLOR)
	if indoor_weight > 0.0:
		draw_texture_rect(_a01_night_indoor, full_rect, false, Color(0.82, 0.88, 0.92, 0.28 * indoor_weight))
	if outdoor_weight > 0.0:
		draw_texture_rect(_a01_night_outdoor, full_rect, false, Color(0.82, 0.88, 0.92, 0.28 * outdoor_weight))
	draw_rect(full_rect, Color(0.015, 0.025, 0.035, 0.58))
	if indoor_weight > 0.0:
		draw_texture_rect(_a01_night_indoor, A01_MAIN_VIEW_RECT, false, Color(1.0, 1.0, 1.0, indoor_weight))
	if outdoor_weight > 0.0:
		draw_texture_rect(_a01_night_outdoor, A01_MAIN_VIEW_RECT, false, Color(1.0, 1.0, 1.0, outdoor_weight))
	draw_rect(A01_MAIN_VIEW_RECT, Color(0.04, 0.07, 0.08, 0.7), false, 1.0)

func _draw_a01_light_effect(indoor: bool, opacity: float) -> void:
	if opacity <= 0.0:
		return
	# Map the existing light-stream effect toward the signed bottle anchor without transforming source art.
	var effect_scale := Vector2(1.13, 1.0)
	draw_set_transform(A01_MAIN_VIEW_RECT.position, 0.0, effect_scale)
	_draw_white_light(indoor, opacity)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_a01_bottle(visual: String) -> void:
	var canvas_size := Vector2(A01_BOTTLE_CANVAS_SIZE) * A01_BOTTLE_SCALE
	var body := _a01_closed_bottle
	if visual == "opened_green_drop":
		body = _a01_open_body
	draw_texture_rect(body, Rect2(A01_BOTTLE_ORIGIN, canvas_size), false)
	if visual == "unknown_glyphs":
		_draw_a01_glyphs()
	if visual == "opened_green_drop":
		var cap_offset := _a01_cap_offset_at(_motion_time) / 1.6
		draw_texture_rect(_a01_open_cap, Rect2(A01_BOTTLE_ORIGIN + cap_offset, canvas_size), false)
		var mouth := A01_BOTTLE_ORIGIN + A01_BOTTLE_MOUTH_ANCHOR * A01_BOTTLE_SCALE
		_draw_green_mouth_glow(mouth)

func _draw_a01_trial_visual(visual: String) -> void:
	var indoor_weight := 0.0
	var outdoor_weight := 0.0
	var transitioning := _beat == 1 and _motion_time < NIGHT_ENVIRONMENT_TRANSITION_SECONDS
	if transitioning:
		outdoor_weight = _night_environment_transition_fraction_at(_motion_time)
		indoor_weight = 1.0 - outdoor_weight
	elif visual == "night_indoor":
		indoor_weight = 1.0
	else:
		outdoor_weight = 1.0
	_draw_a01_background(indoor_weight, outdoor_weight)
	if transitioning:
		_draw_a01_light_effect(true, indoor_weight)
		_draw_a01_light_effect(false, outdoor_weight)
	elif visual == "night_indoor":
		_draw_a01_light_effect(true, 1.0)
	elif visual == "night_outdoor":
		_draw_a01_light_effect(false, 1.0)
	elif visual == "unknown_glyphs":
		_draw_a01_light_effect(false, 0.12)
	_draw_a01_bottle(visual)

func _draw_legacy_visual(visual: String) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("12191f"))
	var panel := Rect2(20, 78, 285, 216)
	draw_rect(panel, Color("1e2a30"))
	draw_rect(panel, Color("6e827d"), false, 1.5)
	var copy_panel := Rect2(320, 78, 300, 216)
	if _paper_high_contrast and performance_key == "night":
		pass
	elif InkUi.enabled() and not _paper_high_contrast:
		draw_style_box(InkUi.panel(), copy_panel)
	else:
		draw_rect(copy_panel, Color.BLACK if _paper_high_contrast else Color("202a2d"))
		draw_rect(copy_panel, Color.WHITE if _paper_high_contrast else Color("596c68"), false, 2.0 if _paper_high_contrast else 1.0)
	var hammer_shot := performance_key == "sealed" and visual == "hammer_test"
	var night_scene_transition := performance_key == "night" and _beat == 1 and _motion_time < NIGHT_ENVIRONMENT_TRANSITION_SECONDS
	if night_scene_transition:
		var open_air_fraction := _night_environment_transition_fraction_at(_motion_time)
		if _trial_night_indoor != null and _trial_night_outdoor != null:
			_draw_night_background(true)
			_draw_night_background(false, open_air_fraction)
		else:
			_draw_night_environment(true, 1.0 - open_air_fraction)
			_draw_night_environment(false, open_air_fraction)
		_draw_white_light(true, 1.0 - open_air_fraction)
		_draw_white_light(false, open_air_fraction)
		_draw_night_ground_bounce()
	elif visual in ["night_indoor", "night_outdoor", "unknown_glyphs", "opened_green_drop"]:
		_draw_night_background(visual == "night_indoor")
		if visual in ["night_indoor", "night_outdoor"]:
			_draw_white_light(visual == "night_indoor")
			if visual == "night_outdoor":
				_draw_night_ground_bounce()
	if hammer_shot:
		var embed_fraction := _hammer_embed_fraction_at(_motion_time)
		_draw_hammer_surface()
		_draw_bottle(false, false, false, Vector2(164, 218 + 18.0 * embed_fraction), 0.78, PI * 0.5)
		_draw_hammer_brick_foreground(embed_fraction)
	elif _can_draw_sealed_object_trial(visual):
		draw_texture(_trial_sealed_object, Vector2(20, 78))
	elif _can_draw_closed_night_trial(visual):
		var night_offset := Vector2(0, 20) if visual == "night_indoor" else Vector2.ZERO
		draw_texture(_trial_sealed_object, Vector2(20, 78) + night_offset)
		if visual == "unknown_glyphs":
			_draw_glyphs(true)
	elif visual == "opened_green_drop" and _trial_open_body != null and _trial_open_cap != null:
		draw_texture(_trial_open_body, Vector2(20, 78))
		draw_texture(_trial_open_cap, Vector2(20, 78) + OPEN_BOTTLE_CAP_REST_OFFSET * _bottle_cap_open_fraction_at(_motion_time))
		_draw_green_mouth_glow(Vector2(164, 145))
	else:
		var bottle_center := Vector2(164, 208) if visual == "night_indoor" else Vector2(164, 188)
		_draw_bottle(visual == "opened_green_drop", visual == "unknown_glyphs", visual == "opened_green_drop", bottle_center)
	match visual:
		"two_attempts":
			_draw_hands()
		"hammer_test":
			_draw_hammer()
		"leather_pouch":
			_draw_pouch()
		"opened_green_drop":
			_draw_glyphs(false)
	if performance_key != "night":
		draw_string(ThemeDB.fallback_font, Vector2(24, 285), "小瓶｜观察分镜", HORIZONTAL_ALIGNMENT_LEFT, 210, 13, Color("aabeb3"))

func _draw() -> void:
	var visual := _current_visual()
	if _a01_trial_active:
		_draw_a01_trial_visual(visual)
	else:
		_draw_legacy_visual(visual)
	_draw_night_timeline(visual)
