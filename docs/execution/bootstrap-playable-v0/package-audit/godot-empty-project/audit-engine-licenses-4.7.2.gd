extends SceneTree

func _initialize() -> void:
    var version_info: Dictionary = Engine.get_version_info()
    print("ENGINE_VERSION_JSON=", JSON.stringify(version_info, "", true))
    var outputs := [
        ["get_license_text", "godot-engine-license-text.txt"],
        ["get_license_info", "godot-engine-license-info.json"],
        ["get_copyright_info", "godot-engine-copyright-info.json"]
    ]
    var failures := 0
    for entry in outputs:
        var method_name: String = entry[0]
        var output_name: String = entry[1]
        var supported := Engine.has_method(method_name)
        print("METHOD_", method_name, "_SUPPORTED=", supported)
        if not supported:
            failures += 1
            continue
        var value: Variant = Engine.call(method_name)
        var text: String
        if value is String:
            text = value as String
        else:
            text = JSON.stringify(value, "\t", true)
        var output_path := OS.get_environment("AUDIT_OUTPUT_DIR").path_join(output_name)
        var file := FileAccess.open(output_path, FileAccess.WRITE)
        if file == null:
            push_error("Cannot write license output " + output_name)
            failures += 1
            continue
        file.store_string(text)
        file.close()
        print("OUTPUT_", output_name, "_BYTES=", FileAccess.get_file_as_bytes(output_path).size())
    var version_path := OS.get_environment("AUDIT_OUTPUT_DIR").path_join("godot-engine-version.json")
    var vf := FileAccess.open(version_path, FileAccess.WRITE)
    if vf != null:
        vf.store_string(JSON.stringify(version_info, "\t", true) + "\n")
        vf.close()
    else:
        failures += 1
    print("LICENSE_OUTPUT_DIR=", OS.get_environment("AUDIT_OUTPUT_DIR"))
    quit(0 if failures == 0 else 2)
