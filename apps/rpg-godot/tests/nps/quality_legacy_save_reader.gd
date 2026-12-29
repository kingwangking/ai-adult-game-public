extends Node
## Explicit baseline fixtures only; never reads the owner's normal save location.
func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var directory := "user://quality-legacy-inputs"
	var files := DirAccess.get_files_at(directory)
	var passed := 0
	var failed := 0
	for file: String in files:
		if not file.ends_with(".tres"): continue
		var path := directory.path_join(file)
		var before := FileAccess.get_sha256(path)
		SaveFileManager.test_save_file_path = path
		var loaded := SaveFileManager.load_save_file() as SaveFileManager
		var has_world := loaded != null and loaded.game_data != null and not loaded.game_data.level.is_empty()
		var valid := loaded != null and loaded.game_data != null
		valid = valid and (loaded.player_data.has(1) and ResourceLoader.exists(loaded.game_data.level) if has_world \
			else not loaded.nps_activations.is_empty() or not loaded.nps_presentations.is_empty())
		if valid:
			# Round-trip a detached graph; the original copy must remain byte-identical.
			var copy := loaded.duplicate(true) as SaveFileManager
			var output := "user://quality-legacy-output/" + file
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://quality-legacy-output"))
			valid = ResourceSaver.save(copy, output) == OK
			var reloaded := ResourceLoader.load(output, "", ResourceLoader.CACHE_MODE_IGNORE) as SaveFileManager
			valid = valid and reloaded != null and reloaded.game_data.level == loaded.game_data.level \
				and reloaded.game_data.quest_state == loaded.game_data.quest_state \
				and reloaded.nps_activations == loaded.nps_activations and reloaded.nps_presentations == loaded.nps_presentations
			if valid and has_world: valid = reloaded.player_data[1].position == loaded.player_data[1].position
		valid = valid and FileAccess.get_sha256(path) == before
		print("QUALITY_LEGACY_SAVE_SAMPLE name=%s kind=%s valid=%s" % [file, "world" if has_world else "host_or_presentation_snapshot", valid])
		if valid: passed += 1
		else:
			failed += 1
			push_error("QUALITY_LEGACY_SAVE_FAIL " + file)
	SaveFileManager.test_save_file_path = ""
	print("QUALITY_LEGACY_SAVE_RESULT passed=%d failed=%d" % [passed, failed])
	get_tree().quit(0 if passed >= 4 and failed == 0 else 1)
