extends SceneTree

var _passed := 0
var _failed := 0


func _initialize() -> void:
	var appdata := OS.get_environment("APPDATA").replace("\\", "/").simplify_path().to_lower()
	var user_data := OS.get_user_data_dir().replace("\\", "/").simplify_path().to_lower()
	_check("isolated APPDATA is set", not appdata.is_empty())
	_check("Godot user data stays under injected APPDATA", _is_within(user_data, appdata))
	print("W5_PACKAGE_PROFILE_RESULT passed=%d failed=%d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _is_within(path: String, root_path: String) -> bool:
	if path.is_empty() or root_path.is_empty():
		return false
	var root := root_path.trim_suffix("/")
	return path == root or path.begins_with(root + "/")


func _check(label: String, condition: bool) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		push_error("W5 package-profile failure: " + label)
