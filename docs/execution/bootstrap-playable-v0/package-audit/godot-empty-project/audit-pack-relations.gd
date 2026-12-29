extends SceneTree

const AUDIT_PROJECT_PATHS := [
    "res://audit-pack.gd",
    "res://audit-pack-list-9122bf67.gd",
    "res://audit-pack-content-9122bf67.gd",
    "res://audit-engine-licenses-4.7.2.gd",
    "res://inspect-cc0-token-context.gd",
    "res://audit-pack-relations.gd",
    "res://project.godot"
]

func _initialize() -> void:
    var pack_path := OS.get_environment("AUDIT_PACK_PATH")
    var output_path := OS.get_environment("AUDIT_RELATIONS_OUTPUT")
    print("AUDIT_ENGINE=Godot 4.7.2; headless SceneTree; empty project; no game autoloads")
    print("AUDIT_TARGET=", pack_path)
    var loaded := ProjectSettings.load_resource_pack(pack_path, true)
    print("PACK_LOAD=", loaded)
    if not loaded:
        quit(2)
        return
    var paths: Array[String] = []
    _walk("res://", paths)
    paths.sort()
    var pck_paths: Dictionary = {}
    for path in paths:
        if path not in AUDIT_PROJECT_PATHS:
            pck_paths[path] = true
    var out := FileAccess.open(output_path, FileAccess.WRITE)
    if out == null:
        push_error("Cannot open relations output")
        quit(3)
        return
    out.store_line("path\ttype\timporter\tsource_path\ttarget_paths\ttargets_in_candidate_pck\tparse_error")
    var remap_count := 0
    var import_count := 0
    var parse_errors := 0
    var missing_source := 0
    var missing_target := 0
    for path in paths:
        if path in AUDIT_PROJECT_PATHS:
            continue
        var is_remap := path.ends_with(".remap")
        var is_import := path.ends_with(".import")
        if not is_remap and not is_import:
            continue
        if is_remap:
            remap_count += 1
        else:
            import_count += 1
        var config := ConfigFile.new()
        var err := config.load(path)
        if err != OK:
            parse_errors += 1
            out.store_line("%s\t%s\t\t\t\tfalse\t%s" % [path, "remap" if is_remap else "import", str(err)])
            continue
        var importer := str(config.get_value("remap", "importer", ""))
        var source_path := str(config.get_value("deps", "source_file", path.trim_suffix(".remap") if is_remap else path.trim_suffix(".import")))
        var targets: Array[String] = []
        if is_remap or is_import:
            var target := str(config.get_value("remap", "path", ""))
            if not target.is_empty():
                targets.append(target)
            elif is_import and importer == "csv_translation":
                var translation_prefix := source_path.trim_suffix(".csv") + "."
                for candidate in pck_paths.keys():
                    var candidate_path := str(candidate)
                    if candidate_path.begins_with(translation_prefix) and candidate_path.ends_with(".translation"):
                        targets.append(candidate_path)
                targets.sort()
        var targets_present := not targets.is_empty()
        if targets.is_empty():
            missing_target += 1
        for target in targets:
            if not pck_paths.has(target):
                targets_present = false
                missing_target += 1
        if source_path.is_empty():
            missing_source += 1
        out.store_line("%s\t%s\t%s\t%s\t%s\t%s\t" % [path, "remap" if is_remap else "import", importer, source_path, ";".join(targets), str(targets_present)])
    out.close()
    print("CANDIDATE_RESOURCE_PATHS=", pck_paths.size())
    print("REMAP_COUNT=", remap_count)
    print("IMPORT_COUNT=", import_count)
    print("PARSE_ERRORS=", parse_errors)
    print("EMPTY_SOURCE_PATHS=", missing_source)
    print("MISSING_TARGET_REFERENCES=", missing_target)
    print("RELATIONS_OUTPUT=", output_path)
    quit(0 if parse_errors == 0 and missing_source == 0 and missing_target == 0 else 4)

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
