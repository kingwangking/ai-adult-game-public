@tool
class_name SceneContractRead
extends RefCounted
static func node_type(scene: PackedScene, path: NodePath) -> StringName:
	var state := scene.get_state()
	while state != null:
		for index in range(state.get_node_count()):
			if String(state.get_node_path(index)).trim_prefix("./") == String(path).trim_prefix("./"):
				var type := state.get_node_type(index)
				if not type.is_empty(): return type
				var instance := state.get_node_instance(index)
				if instance != null: return node_type(instance, NodePath("."))
		state = state.get_base_scene_state()
	return &""

static func node_property(scene: PackedScene, path: NodePath, property: StringName) -> Variant:
	var state := scene.get_state()
	while state != null:
		for index in range(state.get_node_count()):
			if String(state.get_node_path(index)).trim_prefix("./") != String(path).trim_prefix("./"): continue
			for field in range(state.get_node_property_count(index)):
				if state.get_node_property_name(index, field) == property:
					return state.get_node_property_value(index, field)
			var instance := state.get_node_instance(index)
			if instance != null:
				var value: Variant = root_property(instance, property)
				if value != null: return value
		state = state.get_base_scene_state()
	# Unstored exported defaults matter for nested authored components as well as
	# roots. Keep an explicitly stored null above; only absence reaches this path.
	if property != &"script":
		var script := node_property(scene, path, &"script") as Script
		if script != null: return script.get_property_default_value(property)
	return null

static func script_extends(script: Script, base_path: String) -> bool:
	while script != null:
		if script.resource_path == base_path: return true
		script = script.get_base_script()
	return false
## Static SceneState inheritance inspection; does not instantiate gameplay.
static func root_property(scene: PackedScene, property: StringName) -> Variant:
	var state := scene.get_state()
	var script: Script
	while state != null:
		for node_index in range(state.get_node_count()):
			if state.get_node_path(node_index) != NodePath("."):
				continue
			for index in range(state.get_node_property_count(node_index)):
				var name := state.get_node_property_name(node_index, index)
				if name == property:
					return state.get_node_property_value(node_index, index)
				if name == &"script" and script == null:
					script = state.get_node_property_value(node_index, index) as Script
		state = state.get_base_scene_state()
	return script.get_property_default_value(property) if script != null else null

