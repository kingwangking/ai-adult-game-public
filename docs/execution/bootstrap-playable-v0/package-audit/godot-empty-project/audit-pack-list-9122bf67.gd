extends SceneTree

const AUDIT_PROJECT_PATHS := [
    "res://audit-pack.gd",
    "res://audit-pack-list-9122bf67.gd",
    "res://audit-pack-content-9122bf67.gd",
    "res://audit-engine-licenses-4.7.2.gd",
    "res://inspect-cc0-token-context.gd",
    "res://project.godot"
]

func _initialize() -> void:
    var pack_path := OS.get_environment("AUDIT_PACK_PATH")
    var output_path := OS.get_environment("AUDIT_OUTPUT_TSV")
    print("AUDIT_ENGINE=Godot 4.7.2; mode=headless SceneTree script; empty project; no autoloads")
    print("AUDIT_TARGET=", pack_path)
    var loaded: bool = ProjectSettings.load_resource_pack(pack_path, true)
    print("PACK_LOAD=", loaded)
    if not loaded:
        quit(2)
        return
    print("AUDIT_PROJECT_GODOT=bytes120/sha256b8a27c3ec90795f3420c0607df75814ece69409fd713a262e1014ff473e7a06c; excluded because candidate exports project.binary")
    var out := FileAccess.open(output_path, FileAccess.WRITE)
    if out == null:
        push_error("Cannot open resource listing output")
        quit(3)
        return
    out.store_line("path\tbytes\tsha256")
    var all_paths: Array[String] = []
    _walk("res://", all_paths)
    all_paths.sort()
    var pack_paths := 0
    var audit_paths := 0
    var open_failures := 0
    for path in all_paths:
        if path in AUDIT_PROJECT_PATHS:
            audit_paths += 1
            continue
        var file := FileAccess.open(path, FileAccess.READ)
        if file == null:
            open_failures += 1
            push_error("Cannot open resource path: " + path)
            continue
        var size := file.get_length()
        file.close()
        var sha := FileAccess.get_sha256(path)
        out.store_line("%s\t%d\t%s" % [path, size, sha])
        pack_paths += 1
    out.close()
    print("ENUMERATED_VISIBLE_PATHS=", all_paths.size())
    print("AUDIT_PROJECT_PATHS_EXCLUDED=", audit_paths)
    print("PACK_RESOURCE_PATHS=", pack_paths)
    print("OPEN_FAILURES=", open_failures)
    print("LISTING=", output_path)
    quit(0 if open_failures == 0 else 4)

func _walk(path: String, out: Array[String]) -> void:
    var dir := DirAccess.open(path)
    if dir == null:
        push_error("Cannot open resource directory: " + path)
        return
    dir.include_hidden = true
    var directories := dir.get_directories()
    directories.sort()
    for name in directories:
        if name == "." or name == "..":
            continue
        _walk(path.path_join(name), out)
    var files := dir.get_files()
    files.sort()
    for name in files:
        out.append(path.path_join(name))
