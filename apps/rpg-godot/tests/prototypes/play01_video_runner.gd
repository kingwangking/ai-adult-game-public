extends "res://tests/prototypes/play01_runner.gd"
## Uses the already-generated synthetic Theora fixture, never a new story film.
const FIXTURE := "res://tests/fixtures/gv001/program-test.ogv"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_video_run.call_deferred()

func _video_run() -> void:
	SaveFileManager.test_save_file_path = "user://play01-video-entry.tres"
	Debugger.set_process_unhandled_key_input(false)
	DataManager.reset_file_data()
	var old_reduced := Globals.user_prefs.reduced_motion
	var video_scene := load("res://scenes/nps/video_stage.tscn") as PackedScene
	var entry_scene := load("res://scenes/nps/play01_entry.tscn") as PackedScene
	var destination := load("res://scenes/levels/play01_home.tscn") as PackedScene
	var payload := NPSVideoStageMedia.new()
	payload.usage_id = "play01-existing-synthetic-video"
	payload.revision = "1"
	payload.source_path = FIXTURE
	payload.sha256 = FileAccess.get_sha256(FIXTURE)
	payload.expected_duration_seconds = 3.0
	payload.caption = "已有合成视频 · 仅验证程序媒体绑定"
	_check(payload.validation_error().is_empty(), "existing hashed video fixture is consumable")
	var sequence: Array[PackedScene] = [video_scene]
	_check(NPSOpeningEntry.configuration_error(sequence, destination, "play01_world_opening", "frm_map_rural_village") == "opening_video_media_missing", "video opening without media is rejected before playback")
	_check(NPSOpeningEntry.configuration_error(sequence, destination, "play01_world_opening", "frm_map_rural_village", [payload, payload]) == "opening_media_count_mismatch", "media count must match configured stages")
	# Exercise actual Resource/Scene serialization, not just a runtime setter.
	var media_file := "user://play01-config-video-media.tres"
	var scene_file := "user://play01-config-video-entry.tscn"
	_check(ResourceSaver.save(payload, media_file) == OK, "video media configuration serializes")
	payload = ResourceLoader.load(media_file, "", ResourceLoader.CACHE_MODE_IGNORE) as NPSVideoStageMedia
	var authored := entry_scene.instantiate() as NPSOpeningEntry
	authored.stages = sequence
	authored.media = [payload]
	var packed := PackedScene.new()
	_check(packed.pack(authored) == OK and ResourceSaver.save(packed, scene_file) == OK, "opening Scene serializes its media and destination bindings")
	authored.free()
	var configured := ResourceLoader.load(scene_file, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	_check(configured != null, "serialized opening configuration reloads")
	print("PLAY01_VIDEO_CONFIG scene_sha=", FileAccess.get_sha256(scene_file), " media_sha=", FileAccess.get_sha256(media_file))
	for mode: String in ["normal", "reduced", "skip"]:
		Globals.user_prefs.reduced_motion = mode == "reduced"
		var entry := configured.instantiate() as NPSOpeningEntry
		add_child(entry)
		await _wait_frames(4)
		var conductor := entry.get_node("NPSConductor") as NPSConductor
		var stage := conductor.current as NPSVideoStage
		_check(stage != null and conductor.active, mode + " uses the existing VideoStage through configured media")
		if stage == null: break
		_check(stage.caption_label.text == payload.caption, mode + " actually consumes configured video caption")
		if mode == "reduced":
			_check(not stage.video_player.visible and stage.continue_button.visible, "reduced motion exposes existing still/text continuation")
			stage.continue_button.pressed.emit()
		else:
			await get_tree().create_timer(0.4).timeout
			_check(stage.video_player.stream_position > 0.0, mode + " decoder advances actual stream position")
			if mode == "normal":
				conductor.pause_presentation()
				var stopped := stage.video_player.stream_position
				await get_tree().create_timer(0.2).timeout
				_check(stage.video_player.paused and absf(stage.video_player.stream_position - stopped) < 0.05, "configured video freezes on Pause")
				conductor.resume_presentation()
			else: conductor.skip_all()
		var deadline := Time.get_ticks_msec() + 8000
		while _find_home() == null or SceneManager.get("_loading_in_progress") == true:
			if Time.get_ticks_msec() > deadline: break
			await get_tree().create_timer(0.05).timeout
		var world := _find_home()
		_check(world != null and not get_tree().paused, mode + " returns to legal movable World")
		_check((DataManager.get_file_data() as SaveFileManager).nps_activations.is_empty(), mode + " never registers or completes O01")
		if world != null:
			await _walk_after(world)
			world.queue_free()
		await _wait_frames(4)
	Globals.user_prefs.reduced_motion = old_reduced
	print("PLAY01_VIDEO_RESULT passed=%d failed=%d" % [checks - failures.size(), failures.size()])
	get_tree().quit(0 if failures.is_empty() else 2)
