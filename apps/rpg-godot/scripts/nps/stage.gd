class_name NPSStage
extends Control
## Shared lifecycle, independent internal art. NEVER writes Canon or rewards.
signal ready_for_play(token: String)
signal cue_reached(cue_id: String, token: String)
signal interaction_requested(checkpoint_id: String, value: String, token: String)
signal presentation_finished(outcome: String, token: String)
signal stage_failed(reason: String, token: String)
signal presentation_checkpoint(snapshot: Dictionary, token: String)

var token: String = ""
var state: String = "detached"
var reduced_motion: bool = false
var _accessible_captions: Array[Label] = []

func _enter_tree() -> void:
    add_to_group("nps_accessibility_stage")

func register_accessible_caption(label: Label, base_size: int, base_color: Color = Color("f4ead4")) -> void:
    if label == null or not is_instance_valid(label):
        return
    label.set_meta("nps_caption_base_font_size", maxi(1, base_size))
    label.set_meta("nps_caption_base_font_color", base_color)
    if not _accessible_captions.has(label):
        _accessible_captions.append(label)
    var text_scale := 1.0
    var high_contrast := false
    if Globals.user_prefs != null:
        text_scale = Globals.user_prefs.ui_text_scale
        high_contrast = Globals.user_prefs.high_contrast_ui
    apply_accessibility_preferences(text_scale, high_contrast)

func apply_accessibility_preferences(text_scale: float, high_contrast: bool) -> void:
    var scale_factor := clampf(text_scale, 0.9, 1.4)
    for label: Label in _accessible_captions:
        if not is_instance_valid(label):
            continue
        var base_size := int(label.get_meta("nps_caption_base_font_size", 14))
        var base_color: Color = label.get_meta("nps_caption_base_font_color", Color("f4ead4"))
        label.add_theme_font_size_override("font_size", maxi(1, roundi(float(base_size) * scale_factor)))
        label.add_theme_color_override("font_color", Color.WHITE if high_contrast else base_color)
        if high_contrast:
            label.add_theme_color_override("font_outline_color", Color.BLACK)
            label.add_theme_constant_override("outline_size", 2)
        else:
            label.remove_theme_color_override("font_outline_color")
            label.remove_theme_constant_override("outline_size")

func prepare(context: Dictionary, _media: Resource, _checkpoint: Dictionary) -> void:
    if state != "detached":
        stage_failed.emit("invalid_state", token)
        return
    token = str(context.get("token", ""))
    if token.is_empty():
        stage_failed.emit("no_token", token)
        return
    apply_presentation_preferences(Globals.user_prefs.reduced_motion if Globals.user_prefs != null else false)
    state = "ready"
    ready_for_play.emit(token)

func play_stage() -> void:
    if state in ["ready", "paused"]:
        state = "playing"

func pause_stage() -> void:
    if state == "playing":
        state = "paused"

func resume_stage() -> void:
    if state == "paused":
        state = "playing"

func skip_stage() -> void:
    finish_stage("skipped")

func abort_stage() -> void:
    finish_stage("aborted")

func finish_stage(outcome: String = "completed") -> void:
    if state in ["playing", "paused"]:
        state = outcome
        presentation_finished.emit(outcome, token)

func cleanup_stage() -> void:
    state = "detached"

func apply_presentation_preferences(value: bool) -> void:
    reduced_motion = value

func capture_presentation_checkpoint() -> Dictionary:
    return {}

func restore_presentation_checkpoint(_snapshot: Dictionary) -> void:
    pass
