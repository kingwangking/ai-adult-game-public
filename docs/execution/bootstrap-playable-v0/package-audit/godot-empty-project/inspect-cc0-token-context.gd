extends SceneTree
func _initialize() -> void:
    var target := OS.get_environment("AUDIT_PACK_PATH")
    print("LOAD=", ProjectSettings.load_resource_pack(target, true))
    var class_re := RegEx.new()
    class_re.compile("(?i)[A-Z0-9_-]")
    var token_re := RegEx.new()
    token_re.compile("(?i)CC0|CC-BY|Creative Commons")
    for path in ["res://entities/enemies/g08/g08_training_sling.tres.remap", "res://scripts/state_machine/icons/StateInputListener.svg.import"]:
        var f := FileAccess.open(path, FileAccess.READ)
        if f == null:
            print("MISSING=", path)
            continue
        var data := f.get_buffer(f.get_length())
        f.close()
        var text := data.get_string_from_ascii()
        var matches := token_re.search_all(text)
        print("RESOURCE=", path, " BYTES=", data.size(), " MATCHES=", matches.size())
        for m in matches:
            var at := m.get_start()
            var before := text.substr(at - 1, 1) if at > 0 else ""
            var after := text.substr(m.get_end(), 1) if m.get_end() < text.length() else ""
            var pre_kind := "boundary" if before.is_empty() else ("alnum_or_id" if class_re.search(before) != null else "separator")
            var post_kind := "boundary" if after.is_empty() else ("alnum_or_id" if class_re.search(after) != null else "separator")
            print("  TOKEN=", m.get_string().to_upper(), " OFFSET=", at, " PREV=", pre_kind, " NEXT=", post_kind)
    quit(0)
