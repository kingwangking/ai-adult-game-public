class_name NPSStageComposition
extends Node2D
## Scene-owned role/camera/animation/media bindings. No Host or Save access.
@export var role_nodes: Dictionary[String, NodePath] = {}
@export var cue_roles: Dictionary[String, String] = {}
@export var cue_animations: Dictionary[String, String] = {}
@export var camera_path: NodePath
@export var animation_path: NodePath
var _motion: Tween

static func scene_validation_error(scene: PackedScene) -> String:
	var roles: Variant = SceneContractRead.root_property(scene, "role_nodes")
	var cues: Variant = SceneContractRead.root_property(scene, "cue_roles")
	for role: String in roles:
		var type := SceneContractRead.node_type(scene, roles[role])
		if type.is_empty() or not ClassDB.is_parent_class(type, &"CanvasItem"):
			return "composition_role_path_invalid:" + role
	for cue: String in cues:
		if not roles.has(cues[cue]): return "composition_cue_role_unknown:" + cue
	var camera: NodePath = SceneContractRead.root_property(scene, "camera_path")
	if not camera.is_empty() and SceneContractRead.node_type(scene, camera) != &"Camera2D":
		return "composition_camera_path_invalid"
	var animation: NodePath = SceneContractRead.root_property(scene, "animation_path")
	var clips: Variant = SceneContractRead.root_property(scene, "cue_animations")
	if not animation.is_empty() or not clips.is_empty():
		if animation.is_empty() or SceneContractRead.node_type(scene, animation) != &"AnimationPlayer":
			return "composition_animation_path_invalid"
		var libraries: Variant = SceneContractRead.node_property(scene, animation, &"libraries")
		for cue: String in clips:
			var clip := String(clips[cue])
			var library := clip.get_slice("/", 0) if clip.contains("/") else ""
			var key := clip.get_slice("/", 1) if clip.contains("/") else clip
			# Godot exports AnimationMixer's dictionary as libraries/<name> properties.
			var binding: Variant = libraries.get(library) if libraries is Dictionary else SceneContractRead.node_property(scene, animation, StringName("libraries/" + library))
			if not binding is AnimationLibrary or not binding.has_animation(key):
				return "composition_animation_missing:" + clip
	return ""

func apply_beat(beat: Dictionary, reduced: bool) -> void:
	var active_role := str(cue_roles.get(str(beat.get("cue", "")), ""))
	for role: String in role_nodes:
		var actor := get_node_or_null(role_nodes[role]) as CanvasItem
		if actor != null:
			actor.modulate.a = 1.0 if active_role.is_empty() or role == active_role else 0.35
	var camera := get_node_or_null(camera_path) as Camera2D if not camera_path.is_empty() else null
	if is_instance_valid(_motion):
		_motion.kill()
	if camera != null:
		var focus := Vector2(float(beat.get("focus_x", 320.0)), 106)
		var zoom := Vector2.ONE * float(beat.get("zoom", 1.0))
		if reduced:
			camera.position = focus
			camera.zoom = zoom
		else:
			_motion = create_tween().set_parallel(true)
			_motion.tween_property(camera, "position", focus, 0.52)
			_motion.tween_property(camera, "zoom", zoom, 0.52)
	var animation := get_node_or_null(animation_path) as AnimationPlayer if not animation_path.is_empty() else null
	var clip := str(cue_animations.get(str(beat.get("cue", "")), ""))
	if animation != null:
		animation.stop()
		if not reduced and not clip.is_empty() and animation.has_animation(clip):
			animation.play(clip)

func set_paused(value: bool) -> void:
	if is_instance_valid(_motion) and _motion.is_valid():
		if value: _motion.pause()
		else: _motion.play()
	var animation := get_node_or_null(animation_path) as AnimationPlayer if not animation_path.is_empty() else null
	if animation != null:
		if value: animation.pause()
		elif not animation.current_animation.is_empty(): animation.play()

func cleanup() -> void:
	if is_instance_valid(_motion):
		_motion.kill()
	_motion = null
	var animation := get_node_or_null(animation_path) as AnimationPlayer if not animation_path.is_empty() else null
	if animation != null: animation.stop()
