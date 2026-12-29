class_name NPSOpeningEntry
extends Node
## New-game-only, display-only sequence. Uses the existing conductor without a
## Host activation; the destination World still requires its real door input.
@export var stages: Array[PackedScene] = []
@export var media: Array[Resource] = []
@export var presentation_id: String = ""
@export var destination: PackedScene
@export var map_id: String = ""
var _transitioning := false
signal opening_failed(reason: String)

static func configuration_error(sequence: Variant, target: Variant, id: String, world_map: String, stage_media: Variant = []) -> String:
	if not id.is_valid_identifier() or not world_map.is_valid_identifier(): return "opening_identity_invalid"
	if not target is PackedScene or not SceneContractRead.script_extends(SceneContractRead.root_property(target, &"script"), "res://scripts/frm/frm_world_level.gd"):
		return "opening_destination_invalid"
	if str(SceneContractRead.root_property(target, &"map_id")) != world_map: return "opening_destination_map_mismatch"
	if not sequence is Array or sequence.is_empty(): return "opening_stages_missing"
	if stage_media != null and not stage_media is Array: return "opening_media_invalid"
	var payloads: Array = stage_media if stage_media is Array else []
	if not payloads.is_empty() and payloads.size() != sequence.size(): return "opening_media_count_mismatch"
	for index in range(sequence.size()):
		var scene: Variant = sequence[index]
		if not scene is PackedScene or not SceneContractRead.script_extends(SceneContractRead.root_property(scene, &"script"), "res://scripts/nps/stage.gd"):
			return "opening_stage_invalid"
		var score: Variant = SceneContractRead.root_property(scene, &"score")
		if score is NPSStageScore and (not score.validation_error().is_empty() or score.event_id != id or score.map_id != world_map):
			return "opening_stage_context_mismatch"
		var payload: Variant = payloads[index] if not payloads.is_empty() else null
		if payload != null and (not payload is Resource or (payload.has_method("validation_error") and not str(payload.call("validation_error")).is_empty())):
			return "opening_media_invalid"
		if SceneContractRead.script_extends(SceneContractRead.root_property(scene, &"script"), "res://scripts/nps/video_stage.gd") and not payload is NPSVideoStageMedia:
			return "opening_video_media_missing"
	return ""

func _ready() -> void:
	# Acquiring NPS pause before the existing loading fade ends would freeze
	# that fade and prevent load_complete. Consume the platform handoff first.
	if SceneManager.get("_loading_in_progress") != true:
		_begin.call_deferred()

func start_scene() -> void:
	# SceneManager already offers this post-transition hook; no suspended
	# coroutine or new shared loader API is required.
	_begin.call_deferred()

func _begin() -> void:
	var reason := configuration_error(stages, destination, presentation_id, map_id, media)
	if not reason.is_empty():
		_reject(reason)
		return
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	if conductor == null:
		_reject("opening_conductor_missing")
		return
	conductor.set_presentation_context({"event_id": presentation_id, "map_id": map_id})
	conductor.ended.connect(_ended)
	if not conductor.start_presentation(presentation_id, stages, media):
		_reject("opening_start_rejected")

func _reject(reason: String) -> void:
	opening_failed.emit(reason)
	var panel := VBoxContainer.new()
	var label := Label.new()
	label.text = "开篇内容暂不可用，存档保持不变。\n" + reason
	panel.add_child(label)
	var back := Button.new()
	back.text = "返回标题"
	back.pressed.connect(func(): SceneManager.swap_scenes(str(ProjectSettings.get_setting("application/run/main_scene")), get_tree().root, self))
	panel.add_child(back)
	add_child(panel)
	back.grab_focus()

func _ended(_id: String, outcome: String) -> void:
	if outcome not in ["completed", "skipped"]:
		_reject("opening_" + outcome)
		return
	if _transitioning:
		return
	_transitioning = true
	_enter_world.call_deferred()

func _enter_world() -> void:
	if destination == null or destination.resource_path.is_empty():
		_reject("opening_destination_missing")
		return
	SceneManager.swap_scenes(destination.resource_path, get_tree().root, self, Const.TRANSITION.FADE_TO_WHITE)
