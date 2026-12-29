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
    var output_path := OS.get_environment("AUDIT_FINDINGS_TSV")
    print("AUDIT_ENGINE=Godot 4.7.2; mode=headless SceneTree script; empty project; no autoloads")
    print("AUDIT_TARGET=", pack_path)
    var loaded: bool = ProjectSettings.load_resource_pack(pack_path, true)
    print("PACK_LOAD=", loaded)
    if not loaded:
        quit(2)
        return
    var patterns := [
        ["credential_high_confidence", "(?i)(?:AKIA[0-9A-Z]{16}|ASIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9_]{24,}|xox[baprs]-[A-Za-z0-9-]{20,}|sk-[A-Za-z0-9]{24,})"],
        ["private_key_pem", "-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"],
        ["credential_assignment", "(?i)(?:api[_-]?key|access[_-]?token|client[_-]?secret|password|passwd|bearer)\\s*[:=]\\s*[\\\"']?[A-Za-z0-9_./+=-]{16,}"],
        ["absolute_workstation_path", "(?i)(?:[A-Z]:\\\\(?:Users\\\\wangc|Dev\\\\Repos\\\\_verification|Dev\\\\Repos\\\\_campaign-worktrees)|/Users/[A-Za-z0-9._-]+|/home/[A-Za-z0-9._-]+)"],
        ["private_art_path_marker", "(?i)internal_art"],
        ["private_book_root_reference", "(?i)BOOK-FRM"],
        ["book_epub_reference", "(?i)\\.epub"],
        ["book_docx_reference", "(?i)\\.docx"],
        ["book_pdf_reference", "(?i)\\.pdf"],
        ["runtime_user_save_path_reference", "(?i)user://[^\\s\\\"']+"],
        ["license_spdx_marker", "(?i)SPDX-License-Identifier"],
        ["license_mit_phrase", "(?i)MIT License"],
        ["license_gpl_phrase", "(?i)GNU GENERAL PUBLIC LICENSE"],
        ["license_apache_phrase", "(?i)Apache License"],
        ["license_creative_commons_phrase", "(?i)Creative Commons"],
        ["license_cc_by_token", "(?i)CC-BY"],
        ["license_cc0_token", "(?i)CC0"],
        ["copyright_marker", "(?i)(?:Copyright \\(c\\)|Copyright ©)"]
    ]
    var regexes: Array[RegEx] = []
    for entry in patterns:
        var re := RegEx.new()
        var err := re.compile(entry[1])
        if err != OK:
            push_error("Regex compile failed for " + entry[0] + ": " + str(err))
            quit(3)
            return
        regexes.append(re)
    var out := FileAccess.open(output_path, FileAccess.WRITE)
    if out == null:
        push_error("Cannot open scan findings output")
        quit(4)
        return
    out.store_line("path\ttag\tmatch_count")
    var paths: Array[String] = []
    _walk("res://", paths)
    paths.sort()
    var scanned := 0
    var bytes_scanned := 0
    var audit_files := 0
    var error_count := 0
    var finding_rows := 0
    for path in paths:
        if path in AUDIT_PROJECT_PATHS:
            audit_files += 1
            continue
        var file := FileAccess.open(path, FileAccess.READ)
        if file == null:
            error_count += 1
            push_error("Cannot open resource for byte scan: " + path)
            continue
        var size := file.get_length()
        var data := file.get_buffer(size)
        file.close()
        scanned += 1
        bytes_scanned += size
        var text := data.get_string_from_ascii()
        for i in range(patterns.size()):
            var matches := regexes[i].search_all(text)
            if matches.size() > 0:
                finding_rows += 1
                out.store_line("%s\t%s\t%d" % [path, patterns[i][0], matches.size()])
    out.close()
    print("SCAN_ENCODING=ASCII byte mapping; non-ASCII bytes replaced; signatures are ASCII")
    print("SCANNED_RESOURCE_COUNT=", scanned)
    print("SCANNED_RESOURCE_BYTES=", bytes_scanned)
    print("AUDIT_PROJECT_PATHS_EXCLUDED=", audit_files)
    print("OPEN_ERRORS=", error_count)
    print("PATH_CATEGORY_FINDING_ROWS=", finding_rows)
    print("FINDINGS_TSV=", output_path)
    quit(0 if error_count == 0 else 5)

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
