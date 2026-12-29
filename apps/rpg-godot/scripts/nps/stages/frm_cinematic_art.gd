class_name FRMCinematicArt
extends Control
## Stage-local cinematic presentation layer for existing CH<=99 scenes.
## This node owns textures and camera/light motion only; it has no Host or Save access.

@export_enum("li_treatment", "caixia_raid") var art_pack: String = "li_treatment"
## Test seam for exercising the no-art fallback. Leave empty in production scenes.
@export_file("*.svg") var atlas_path_override: String = ""

const TREATMENT_ATLAS := "res://content/narrative/visuals/frm_li_treatment_atlas.svg"
const CAIXIA_ATLAS := "res://content/narrative/visuals/frm_caixia_raid_atlas.svg"
const FOCUS_GLOW := "res://content/narrative/visuals/frm_cinematic_focus.svg"
const FRAME_SIZE := Vector2(640.0, 360.0)
const ATLAS_COLUMNS := 2
const TRANSITION_SECONDS := 0.48
const CAMERA_SECONDS := 3.8
const CAMERA_SECONDS_BY_CUE := {
	"night_alarm": 2.4,
	"route_choice": 3.1,
	"forest_approach": 1.7,
	"peak_disguise": 2.8,
	"small_hall_collapse": 0.82,
	"death_contract": 2.0,
	"gold_shield": 1.15,
	"gray_talisman": 0.9,
	"fixed_victory": 1.5,
	"retreat_rumor": 3.0,
	"patient_seen": 2.7,
	"risk_explained": 2.2,
	"family_consents": 2.1,
	"medicine_given": 1.6,
	"residual_toxin_found": 1.8,
	"quiet_wait": 3.1,
	"treatment_confirmed": 2.2,
	"family_rechecks_patient": 2.6
}

const CUE_INDEX := {
	"li_treatment": {
		"patient_seen": 0,
		"risk_explained": 1,
		"family_consents": 2,
		"medicine_given": 3,
		"residual_toxin_found": 4,
		"quiet_wait": 5,
		"treatment_confirmed": 6,
		"family_rechecks_patient": 7
	},
	"caixia_raid": {
		"night_alarm": 0,
		"route_choice": 1,
		"forest_approach": 2,
		"peak_disguise": 3,
		"small_hall_collapse": 4,
		"death_contract": 5,
		"gold_shield": 6,
		"gray_talisman": 7,
		"fixed_victory": 8,
		"retreat_rumor": 9
	}
}

const CAMERA_PROFILE := {
	"patient_seen": {"pan": Vector2(-3.0, 0.0), "zoom": 1.045, "focus": Color("d5c7a1"), "light": 0.20},
	"risk_explained": {"pan": Vector2(-9.0, -3.0), "zoom": 1.085, "focus": Color("d6e0dd"), "light": 0.24},
	"family_consents": {"pan": Vector2(7.0, -2.0), "zoom": 1.07, "focus": Color("edc780"), "light": 0.28},
	"medicine_given": {"pan": Vector2(-5.0, 4.0), "zoom": 1.10, "focus": Color("e4a46c"), "light": 0.30},
	"residual_toxin_found": {"pan": Vector2(6.0, 1.0), "zoom": 1.09, "focus": Color("c9d5a1"), "light": 0.23},
	"quiet_wait": {"pan": Vector2(0.0, -2.0), "zoom": 1.035, "focus": Color("c3b7a1"), "light": 0.13},
	"treatment_confirmed": {"pan": Vector2(8.0, 0.0), "zoom": 1.075, "focus": Color("f0d09a"), "light": 0.32},
	"family_rechecks_patient": {"pan": Vector2(-6.0, -1.0), "zoom": 1.065, "focus": Color("efd7a4"), "light": 0.24},
	"night_alarm": {"pan": Vector2(-7.0, 1.0), "zoom": 1.07, "focus": Color("f3a45c"), "light": 0.24},
	"route_choice": {"pan": Vector2(7.0, 1.0), "zoom": 1.05, "focus": Color("d0c398"), "light": 0.16},
	"forest_approach": {"pan": Vector2(-5.0, 1.0), "zoom": 1.10, "focus": Color("d2be83"), "light": 0.22},
	"peak_disguise": {"pan": Vector2(6.0, 0.0), "zoom": 1.06, "focus": Color("d5c399"), "light": 0.17},
	"small_hall_collapse": {"pan": Vector2(0.0, -4.0), "zoom": 1.10, "focus": Color("dda975"), "light": 0.25},
	"death_contract": {"pan": Vector2(0.0, 2.0), "zoom": 1.045, "focus": Color("d7b18d"), "light": 0.18},
	"gold_shield": {"pan": Vector2(7.0, -1.0), "zoom": 1.085, "focus": Color("f0d366"), "light": 0.32},
	"gray_talisman": {"pan": Vector2(-6.0, -2.0), "zoom": 1.10, "focus": Color("d6e1e8"), "light": 0.26},
	"fixed_victory": {"pan": Vector2(0.0, -2.0), "zoom": 1.055, "focus": Color("f1c779"), "light": 0.28},
	"retreat_rumor": {"pan": Vector2(8.0, 0.0), "zoom": 1.045, "focus": Color("c5c9c6"), "light": 0.15}
}

var current_cue: String = ""
var is_active: bool = false
var atlas_available: bool = false
var fallback_reason: String = ""
## Stage-owned, byte-checked internal trial frames; the atlas remains the fallback.
var trial_frames: Dictionary = {}

var _atlas: Texture2D
var _camera_rig: Control
var _previous_backdrop: TextureRect
var _backdrop: TextureRect
var _focus_glow: TextureRect
var _transition: ColorRect
var _profile: Dictionary = {}
var _motion_elapsed: float = 0.0
var _transition_elapsed: float = TRANSITION_SECONDS

func _ready() -> void:
	# The parent Stage owns story pause semantics. Caixia runs as ALWAYS while
	# the world is paused, so inherit that mode or cue crossfades freeze mid-shot.
	process_mode = Node.PROCESS_MODE_INHERIT
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_layers()
	_load_atlas()
	visible = atlas_available

func present_cue(cue_key: String) -> bool:
	if cue_key.is_empty():
		return false
	if current_cue == cue_key and atlas_available:
		return true
	var previous_texture: Texture2D
	if atlas_available and not current_cue.is_empty() and is_instance_valid(_backdrop):
		previous_texture = _backdrop.texture
	current_cue = cue_key
	_motion_elapsed = 0.0
	_transition_elapsed = 0.0
	_profile = CAMERA_PROFILE.get(cue_key, {})
	if art_pack == "caixia_raid" and cue_key == "gold_shield" and trial_frames.get(cue_key) is Texture2D:
		# The approved private cutaway already fills the viewport; keep its clear
		# top margin intact while retaining the authored focus tint and fade.
		_profile = _profile.duplicate()
		_profile["zoom"] = 1.0
		_profile["pan"] = Vector2.ZERO
	if _profile.is_empty():
		fallback_reason = "visual_cue_unmapped"
		atlas_available = false
		_clear_frame_layers()
		visible = false
		return false
	if _atlas == null:
		_load_atlas()
	var index_map: Dictionary = CUE_INDEX.get(art_pack, {})
	if _atlas == null or not index_map.has(cue_key):
		atlas_available = false
		fallback_reason = "illustration_cue_unmapped"
		_clear_frame_layers()
		visible = false
		return false
	var frame_index := int(index_map[cue_key])
	var column := frame_index % ATLAS_COLUMNS
	var row := int(frame_index / ATLAS_COLUMNS)
	var region := Rect2(Vector2(column * FRAME_SIZE.x, row * FRAME_SIZE.y), FRAME_SIZE)
	var frame := AtlasTexture.new()
	frame.atlas = _atlas
	frame.region = region
	_previous_backdrop.texture = previous_texture
	_previous_backdrop.modulate.a = 1.0 if previous_texture != null else 0.0
	_backdrop.texture = trial_frames.get(cue_key, frame) as Texture2D
	_backdrop.modulate.a = 0.0 if previous_texture != null else 1.0
	_focus_glow.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_transition.color = Color(0.008, 0.012, 0.018, 0.40)
	_reset_camera()
	atlas_available = true
	fallback_reason = ""
	visible = true
	return true

func set_active(active: bool) -> void:
	is_active = active and atlas_available

func stop_motion() -> void:
	is_active = false
	_motion_elapsed = 0.0
	_transition_elapsed = TRANSITION_SECONDS
	_reset_camera()
	_clear_transition_layers()
	if is_instance_valid(_focus_glow):
		_focus_glow.modulate.a = 0.0
	if is_instance_valid(_transition):
		_transition.color.a = 0.0

func reset_visual() -> void:
	stop_motion()
	current_cue = ""
	_profile = {}
	if is_instance_valid(_backdrop):
		_backdrop.texture = null
	_atlas = null
	visible = false

func _process(delta: float) -> void:
	if not is_active:
		return
	_motion_elapsed += delta
	_transition_elapsed = minf(TRANSITION_SECONDS, _transition_elapsed + delta)
	var camera_seconds := float(CAMERA_SECONDS_BY_CUE.get(current_cue, CAMERA_SECONDS))
	var travel := clampf(_motion_elapsed / maxf(0.1, camera_seconds), 0.0, 1.0)
	var eased := travel * travel * (3.0 - 2.0 * travel)
	var target_zoom := float(_profile.get("zoom", 1.05))
	var pan: Vector2 = _profile.get("pan", Vector2.ZERO)
	_camera_rig.scale = Vector2.ONE.lerp(Vector2.ONE * target_zoom, eased)
	_camera_rig.position = pan * eased
	var pulse := 0.90 + sin(_motion_elapsed * 1.7) * 0.10
	var tint: Color = _profile.get("focus", Color.WHITE)
	_focus_glow.modulate = Color(tint.r, tint.g, tint.b, float(_profile.get("light", 0.18)) * pulse)
	var fade := 1.0 - clampf(_transition_elapsed / TRANSITION_SECONDS, 0.0, 1.0)
	_transition.color.a = 0.40 * fade
	if _previous_backdrop.texture != null:
		_previous_backdrop.modulate.a = fade
		_backdrop.modulate.a = 1.0 - fade
		if fade <= 0.0:
			_previous_backdrop.texture = null
			_previous_backdrop.modulate.a = 0.0

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_instance_valid(_camera_rig):
		_camera_rig.pivot_offset = size * 0.5

func _build_layers() -> void:
	_camera_rig = Control.new()
	_camera_rig.name = "CameraRig"
	_camera_rig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_camera_rig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_camera_rig)

	_previous_backdrop = TextureRect.new()
	_previous_backdrop.name = "PreviousBackdrop"
	_previous_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_previous_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_previous_backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	_previous_backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_previous_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_previous_backdrop.modulate.a = 0.0
	_camera_rig.add_child(_previous_backdrop)

	_backdrop = TextureRect.new()
	_backdrop.name = "Backdrop"
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	_backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_camera_rig.add_child(_backdrop)

	_focus_glow = TextureRect.new()
	_focus_glow.name = "FocusGlow"
	_focus_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_focus_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_focus_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_focus_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_focus_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_focus_glow.texture = load(FOCUS_GLOW) as Texture2D
	_camera_rig.add_child(_focus_glow)

	_transition = ColorRect.new()
	_transition.name = "Transition"
	_transition.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_transition.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transition.color = Color(0.008, 0.012, 0.018, 0.0)
	add_child(_transition)

func _load_atlas() -> void:
	var atlas_path := atlas_path_override
	if atlas_path.is_empty():
		atlas_path = TREATMENT_ATLAS if art_pack == "li_treatment" else CAIXIA_ATLAS
	# Imported SVG sources may be remapped to textures in exported PCKs, where
	# the original file path is absent but the resource remains loadable.
	if not ResourceLoader.exists(atlas_path):
		atlas_available = false
		fallback_reason = "illustration_atlas_missing"
		_clear_frame_layers()
		return
	_atlas = ResourceLoader.load(atlas_path) as Texture2D
	atlas_available = _atlas != null
	if not atlas_available:
		fallback_reason = "illustration_atlas_unreadable"
		_clear_frame_layers()

func _clear_transition_layers() -> void:
	if is_instance_valid(_previous_backdrop):
		_previous_backdrop.texture = null
		_previous_backdrop.modulate.a = 0.0
	if is_instance_valid(_backdrop):
		_backdrop.modulate.a = 1.0

func _clear_frame_layers() -> void:
	_clear_transition_layers()
	if is_instance_valid(_backdrop):
		_backdrop.texture = null

func _reset_camera() -> void:
	if is_instance_valid(_camera_rig):
		_camera_rig.scale = Vector2.ONE
		_camera_rig.position = Vector2.ZERO
		_camera_rig.pivot_offset = size * 0.5
