extends SceneTree
func _initialize() -> void:
    var pack_path := OS.get_environment("AUDIT_PACK_PATH")
    print("PACK_TARGET=", pack_path)
    var loaded: bool = ProjectSettings.load_resource_pack(pack_path, false)
    print("PACK_LOAD=", loaded)
    quit(0 if loaded else 2)
