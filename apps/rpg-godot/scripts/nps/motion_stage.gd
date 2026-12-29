extends NPSStage
## New fourth art form: moving motif controlled internally, zero Conductor edits.
@onready var motif: ColorRect = $Motif
@onready var toggle: Button = $Pause
@onready var next: Button = $Next
var animation: Tween

func _ready() -> void:
    toggle.pressed.connect(_toggle)
    next.pressed.connect(_next)

func play_stage() -> void:
    super.play_stage()
    if state != "playing":
        return
    motif.pivot_offset = motif.size / 2.0
    _sync_motion()
    cue_reached.emit("motif_motion_started", token)

func apply_presentation_preferences(value: bool) -> void:
    super.apply_presentation_preferences(value)
    if is_instance_valid(motif):
        _sync_motion()
    _sync_pause_label()

func _sync_motion() -> void:
    if is_instance_valid(animation):
        animation.kill()
    animation = null
    if not is_instance_valid(motif):
        return
    if reduced_motion:
        motif.rotation = 0.0
        return
    if state != "playing":
        return
    animation = create_tween()
    animation.set_loops()
    animation.tween_property(motif, "rotation", 1.1, 1.0).set_trans(Tween.TRANS_SINE)
    animation.tween_property(motif, "rotation", -1.1, 1.0).set_trans(Tween.TRANS_SINE)

func pause_stage() -> void:
    if state == "playing":
        super.pause_stage()
        if is_instance_valid(animation):
            animation.pause()
        _sync_pause_label()

func resume_stage() -> void:
    if state == "paused":
        super.resume_stage()
        if reduced_motion:
            motif.rotation = 0.0
        elif is_instance_valid(animation):
            animation.play()
        else:
            _sync_motion()
        _sync_pause_label()

func _sync_pause_label() -> void:
    if not is_instance_valid(toggle):
        return
    if state == "paused":
        toggle.text = "继续演出" if reduced_motion else "继续动画"
    else:
        toggle.text = "暂停演出" if reduced_motion else "暂停动画"

func _toggle() -> void:
    if state == "playing":
        pause_stage()
    elif state == "paused":
        resume_stage()

func _next() -> void:
    if state in ["playing", "paused"]:
        finish_stage("completed")

func finish_stage(outcome: String = "completed") -> void:
    if state not in ["playing", "paused"]:
        return
    if is_instance_valid(animation):
        animation.kill()
    animation = null
    if is_instance_valid(motif):
        motif.rotation = 0.0
    super.finish_stage(outcome)

func cleanup_stage() -> void:
    if is_instance_valid(animation):
        animation.kill()
    animation = null
    if is_instance_valid(motif):
        motif.rotation = 0.0
    super.cleanup_stage()
