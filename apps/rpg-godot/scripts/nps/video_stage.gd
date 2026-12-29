class_name NPSVideoStage
extends NPSStage
## Thin native VideoStreamPlayer stage. It never settles gameplay or Canon.

const PLAYBACK_START_TIMEOUT_SECONDS := 2.0
const PLAYBACK_STALL_TIMEOUT_SECONDS := 1.5
const POSITION_PROGRESS_EPSILON := 0.01
const EXPECTED_DURATION_TOLERANCE_SECONDS := 0.35

@onready var video_player: VideoStreamPlayer = $Video
@onready var caption_label: Label = $CaptionPanel/Caption
@onready var fallback_label: Label = $FallbackPanel/Fallback
@onready var playback_button: Button = $Controls/Playback
@onready var continue_button: Button = $Controls/Continue
@onready var skip_button: Button = $Controls/Skip
@onready var mute_button: Button = $Controls/Mute

var _media: NPSVideoStageMedia
var _video_stream: VideoStream
var _playback_started := false
var _terminal := false
var _audio_muted := false
var _max_stream_position := 0.0
var _watchdog_elapsed := 0.0
var _no_progress_elapsed := 0.0
var _progress_seen := false

func _ready() -> void:
	video_player.finished.connect(_on_video_finished)
	playback_button.pressed.connect(_toggle_playback)
	continue_button.pressed.connect(_continue_playback)
	skip_button.pressed.connect(skip_stage)
	mute_button.pressed.connect(_toggle_audio)
	register_accessible_caption(caption_label, 18)
	register_accessible_caption(fallback_label, 18)
	fallback_label.get_parent().hide()
	video_player.hide()
	_set_controls_enabled(false)

func _process(delta: float) -> void:
	if state != "playing" or not _playback_started or reduced_motion or _terminal \
		or not is_instance_valid(video_player):
		return
	_watchdog_elapsed += maxf(delta, 0.0)
	var position := maxf(0.0, video_player.stream_position)
	if position > _max_stream_position + POSITION_PROGRESS_EPSILON:
		_max_stream_position = position
		_progress_seen = _max_stream_position > POSITION_PROGRESS_EPSILON
		_no_progress_elapsed = 0.0
	else:
		_no_progress_elapsed += maxf(delta, 0.0)
	if not _progress_seen and _watchdog_elapsed >= PLAYBACK_START_TIMEOUT_SECONDS:
		_fail("playback_start_timeout")
	elif _progress_seen and _no_progress_elapsed >= PLAYBACK_STALL_TIMEOUT_SECONDS:
		_fail("playback_stalled")

func prepare(context: Dictionary, media: Resource, _checkpoint: Dictionary) -> void:
	if state != "detached":
		stage_failed.emit("invalid_state", token)
		return
	_terminal = false
	_media = null
	_video_stream = null
	token = str(context.get("token", ""))
	if token.is_empty():
		_fail("no_token")
		return
	if not media is NPSVideoStageMedia:
		_fail("invalid_media")
		return

	_media = media as NPSVideoStageMedia
	_video_stream = _media.resolve_stream()
	var validation_error := _media.validation_error_for_stream(_video_stream)
	if not validation_error.is_empty():
		_fail(validation_error)
		return
	if AudioServer.get_bus_index(_media.audio_bus) < 0:
		_fail("missing_audio_bus")
		return

	video_player.stream = _video_stream
	video_player.bus = _media.audio_bus
	video_player.volume = 1.0 if _media.audio_enabled else 0.0
	_audio_muted = not _media.audio_enabled
	_update_mute_label()
	caption_label.text = _media.caption
	caption_label.get_parent().visible = not _media.caption.is_empty()
	fallback_label.get_parent().hide()
	video_player.show()
	_set_controls_enabled(true)
	_playback_started = false
	_max_stream_position = 0.0
	_reset_playback_watchdog()
	state = "ready"
	apply_presentation_preferences(Globals.user_prefs.reduced_motion if Globals.user_prefs != null else false)
	ready_for_play.emit(token)

func play_stage() -> void:
	var previous_state := state
	super.play_stage()
	if state != "playing":
		return
	if reduced_motion:
		if not _playback_started:
			cue_reached.emit("reduced_motion_copy", token)
		return
	if previous_state == "paused":
		if not _playback_started:
			_start_video_from_stable_point()
		else:
			video_player.paused = false
			_reset_playback_watchdog()
		playback_button.text = "暂停"
		return
	if not _playback_started:
		_start_video_from_stable_point()
		cue_reached.emit("video_started", token)
	playback_button.text = "暂停"

func pause_stage() -> void:
	if state != "playing":
		return
	video_player.paused = true
	super.pause_stage()
	_reset_playback_watchdog()
	playback_button.text = "继续播放"

func resume_stage() -> void:
	if state != "paused":
		return
	super.resume_stage()
	if state == "playing":
		if reduced_motion:
			playback_button.text = "继续播放"
			return
		if not _playback_started:
			# VideoStreamPlayer has no portable frame-accurate seek contract.
			# If reduced motion stopped a paused stream, restart from the authored
			# beginning, the stable resume point shared by all clips.
			_start_video_from_stable_point()
		else:
			video_player.paused = false
			_reset_playback_watchdog()
		playback_button.text = "暂停"

func finish_stage(outcome: String = "completed") -> void:
	if state not in ["playing", "paused"] or _terminal:
		return
	_terminal = true
	_stop_video()
	super.finish_stage(outcome)
	_set_controls_enabled(false)

func cleanup_stage() -> void:
	_terminal = true
	_stop_video()
	if is_instance_valid(video_player):
		video_player.stream = null
		video_player.hide()
	if is_instance_valid(fallback_label):
		fallback_label.get_parent().hide()
	_media = null
	_video_stream = null
	_playback_started = false
	_max_stream_position = 0.0
	_progress_seen = false
	_reset_playback_watchdog()
	_set_controls_enabled(false)
	super.cleanup_stage()

func apply_presentation_preferences(value: bool) -> void:
	super.apply_presentation_preferences(value)
	if _media == null or state not in ["ready", "playing", "paused"] or not is_instance_valid(video_player):
		return
	if reduced_motion:
		_stop_video()
		_max_stream_position = 0.0
		video_player.hide()
		caption_label.get_parent().hide()
		var alternative := _media.reduced_motion_copy
		if alternative.is_empty():
			alternative = _media.caption if not _media.caption.is_empty() else _media.fallback_copy
		fallback_label.text = alternative
		fallback_label.get_parent().show()
	else:
		fallback_label.get_parent().hide()
		video_player.show()
		caption_label.get_parent().visible = not _media.caption.is_empty()
		if state in ["playing", "paused"] and not _playback_started:
			# Turning reduced motion off during an active presentation starts the
			# clip from its stable beginning; a paused presentation stays paused.
			if state == "playing":
				_start_video_from_stable_point()
			else:
				video_player.paused = true
	continue_button.disabled = not reduced_motion or state not in ["ready", "playing", "paused"]

func _on_video_finished() -> void:
	if state != "playing" or _terminal:
		return
	var final_position := maxf(_max_stream_position, maxf(0.0, video_player.stream_position))
	if not _progress_seen or final_position <= POSITION_PROGRESS_EPSILON:
		_fail("playback_ended_before_progress")
		return
	if _media != null and _media.expected_duration_seconds > 0.0:
		if final_position < _media.expected_duration_seconds - EXPECTED_DURATION_TOLERANCE_SECONDS:
			_fail("early_playback_end")
			return
		if final_position > _media.expected_duration_seconds + EXPECTED_DURATION_TOLERANCE_SECONDS:
			_fail("duration_mismatch")
			return
	finish_stage("completed")

func _toggle_playback() -> void:
	if state == "playing":
		pause_stage()
	elif state == "paused":
		resume_stage()

func _continue_playback() -> void:
	if reduced_motion and state in ["playing", "paused"]:
		finish_stage("completed")

func _toggle_audio() -> void:
	if _media == null or state not in ["ready", "playing", "paused"]:
		return
	_audio_muted = not _audio_muted
	video_player.volume = 0.0 if _audio_muted else 1.0
	_update_mute_label()

func _update_mute_label() -> void:
	if is_instance_valid(mute_button):
		mute_button.text = "开启声音" if _audio_muted else "静音"

func _set_controls_enabled(enabled: bool) -> void:
	if is_instance_valid(playback_button):
		playback_button.disabled = not enabled
	if is_instance_valid(continue_button):
		continue_button.disabled = not enabled
	if is_instance_valid(skip_button):
		skip_button.disabled = not enabled
	if is_instance_valid(mute_button):
		mute_button.disabled = not enabled

func _stop_video() -> void:
	if not is_instance_valid(video_player):
		return
	video_player.paused = false
	video_player.stop()
	_playback_started = false
	_reset_playback_watchdog()

func _start_video_from_stable_point() -> void:
	if _terminal or _video_stream == null or not is_instance_valid(video_player):
		_fail("media_stream_missing")
		return
	video_player.stream = _video_stream
	video_player.paused = false
	video_player.play()
	_playback_started = true
	_max_stream_position = maxf(0.0, video_player.stream_position)
	_progress_seen = _max_stream_position > POSITION_PROGRESS_EPSILON
	_reset_playback_watchdog()

func _reset_playback_watchdog() -> void:
	_watchdog_elapsed = 0.0
	_no_progress_elapsed = 0.0

func _fail(reason: String) -> void:
	if _terminal:
		return
	_terminal = true
	state = "failed"
	_stop_video()
	if is_instance_valid(video_player):
		video_player.hide()
	if is_instance_valid(fallback_label):
		fallback_label.text = _media.fallback_copy if _media != null and not _media.fallback_copy.is_empty() else "这段演出暂时无法播放。你可以继续游戏。"
		fallback_label.get_parent().show()
	if is_instance_valid(caption_label):
		caption_label.get_parent().hide()
	_set_controls_enabled(false)
	stage_failed.emit(reason, token)
