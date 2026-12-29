class_name NPSStageScore
extends Resource
## Small authored cue list for the existing CH0001–0010 opening NPS Stage.
## This is a fixed presentation contract, not a general-purpose timeline language.

@export var contract_version: int = 1
@export var event_id: String = ""
@export var map_id: String = ""
@export var return_label: String = "返回地图"
@export_enum("stone_chamber", "examination_hall") var composition: String = "stone_chamber"
@export var beats: Array[Dictionary] = []
@export var composition_scene: PackedScene
@export var text_bindings: NPSStageTextBindings

const LEGAL_VISUALS := [
	"zhang", "zhang_result", "han_exam", "han_result", "split_paths",
	"practice", "breakthrough", "strain", "treatment"
]

func validation_error() -> String:
	if contract_version != 1 or not event_id.is_valid_identifier() or not map_id.is_valid_identifier():
		return "score_identity_invalid"
	if return_label.strip_edges().is_empty():
		return "score_return_label_invalid"
	if composition_scene == null and composition not in ["stone_chamber", "examination_hall"]:
		return "score_composition_invalid"
	if composition_scene != null and SceneContractRead.root_property(composition_scene, &"script") != preload("res://scripts/nps/reuse/stage_composition.gd"):
		return "score_composition_contract_invalid"
	if composition_scene != null:
		var binding_error := NPSStageComposition.scene_validation_error(composition_scene)
		if not binding_error.is_empty(): return binding_error
	if text_bindings != null and not text_bindings.validation_error().is_empty():
		return text_bindings.validation_error()
	if beats.is_empty():
		return "score_beats_missing"
	var seen_cues: Dictionary = {}
	for beat: Dictionary in beats:
		if beat.has("text_id") and (not beat.text_id is String or not str(beat.text_id).is_valid_identifier()):
			return "score_text_id_invalid"
		if typeof(beat.get("title", null)) != TYPE_STRING or str(beat.get("title", "")).is_empty():
			return "score_title_invalid"
		if typeof(beat.get("speaker", null)) != TYPE_STRING:
			return "score_speaker_invalid"
		if typeof(beat.get("body", null)) != TYPE_STRING or str(beat.get("body", "")).is_empty():
			return "score_body_invalid"
		var cue_value: Variant = beat.get("cue", null)
		if typeof(cue_value) != TYPE_STRING or not str(cue_value).is_valid_identifier() or seen_cues.has(cue_value):
			return "score_cue_invalid"
		seen_cues[cue_value] = true
		var visual_value: Variant = beat.get("visual", null)
		if typeof(visual_value) != TYPE_STRING or (composition_scene == null and str(visual_value) not in LEGAL_VISUALS):
			return "score_visual_invalid"
		var focus_value: Variant = beat.get("focus_x", null)
		if typeof(focus_value) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(focus_value)) \
				or float(focus_value) < 0.0 or float(focus_value) > 640.0:
			return "score_focus_invalid"
		var zoom_value: Variant = beat.get("zoom", null)
		if typeof(zoom_value) not in [TYPE_INT, TYPE_FLOAT] or not is_finite(float(zoom_value)) \
				or float(zoom_value) < 0.8 or float(zoom_value) > 1.2:
			return "score_zoom_invalid"
	return ""
