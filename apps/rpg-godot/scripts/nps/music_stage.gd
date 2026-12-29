extends NPSStage
## Pure-music dramaturgy: no character portrait or illustrated backdrop.

const FADE_IN_SECONDS := 0.24
const FADE_OUT_SECONDS := 0.18
const SILENCE_DB := -60.0

@onready var sound: AudioStreamPlayer = $Sound
@onready var toggle: Button = $Pause
@onready var next: Button = $Next
var at: float = 0.0
var _target_volume_db := -10.0
var _fade_tween: Tween
var _transitioning := false

func _ready() -> void:
    _target_volume_db = sound.volume_db
    toggle.pressed.connect(_toggle)
    next.pressed.connect(_next)

func play_stage() -> void:
    super.play_stage()
    if state != "playing":
        return
    sound.volume_db = SILENCE_DB
    sound.play(at)
    _fade_sound_to(_target_volume_db, FADE_IN_SECONDS)
    cue_reached.emit("music_is_narrative", token)

func pause_stage() -> void:
    if state == "playing":
        at = sound.get_playback_position()
        _cancel_fade()
        sound.stream_paused = true
        super.pause_stage()

func resume_stage() -> void:
    if state == "paused":
        super.resume_stage()
        if state == "playing":
            sound.volume_db = SILENCE_DB
            if not sound.playing:
                sound.play(at)
            sound.stream_paused = false
            _fade_sound_to(_target_volume_db, FADE_IN_SECONDS)

func _toggle() -> void:
    if _transitioning:
        return
    if state == "playing":
        pause_stage()
        toggle.text = "继续聆听"
    elif state == "paused":
        resume_stage()
        toggle.text = "暂停音乐"

func _next() -> void:
    if state not in ["playing", "paused"] or _transitioning:
        return
    _transitioning = true
    toggle.disabled = true
    next.disabled = true
    if state == "paused" or not sound.playing or sound.stream_paused:
        finish_stage()
        return
    var fade := _fade_sound_to(SILENCE_DB, FADE_OUT_SECONDS)
    fade.finished.connect(_finish_after_fade, CONNECT_ONE_SHOT)

func _finish_after_fade() -> void:
    if state in ["playing", "paused"]:
        finish_stage()

func finish_stage(outcome: String = "completed") -> void:
    if state not in ["playing", "paused"]:
        return
    _stop_sound()
    super.finish_stage(outcome)

func _fade_sound_to(target_db: float, duration: float) -> Tween:
    _cancel_fade()
    var tween := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
    tween.tween_property(sound, "volume_db", target_db, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    _fade_tween = tween
    return tween

func _cancel_fade() -> void:
    if is_instance_valid(_fade_tween) and _fade_tween.is_running():
        _fade_tween.kill()
    _fade_tween = null

func _stop_sound() -> void:
    _cancel_fade()
    if not is_instance_valid(sound):
        return
    sound.stop()
    sound.stream_paused = false
    sound.volume_db = _target_volume_db
    at = 0.0
    _transitioning = false

func cleanup_stage() -> void:
    _stop_sound()
    super.cleanup_stage()
