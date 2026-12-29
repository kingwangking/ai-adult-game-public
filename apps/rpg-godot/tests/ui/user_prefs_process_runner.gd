extends Node
## Fresh-process persistence test for the existing presentation-only UserPrefs resource.

var passed := 0
var failures: Array[String] = []
var mode := "read"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("mode="):
			mode = argument.trim_prefix("mode=")
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("W4_PREFS_PASS ", label)
	else:
		failures.append(label)
		push_error("W4_PREFS_FAIL " + label)

func _run() -> void:
	if mode == "write":
		_run_write()
	else:
		_run_read()
	_finish()

func _run_write() -> void:
	var prefs := Globals.user_prefs as UserPrefs
	_check("presentation preferences loaded before settings route", prefs != null)
	if prefs == null:
		return
	prefs.music_volume = 0.0
	prefs.sfx_volume = 0.65
	prefs.language = str(Const.LANGUAGES[0])
	prefs.ui_text_scale = 1.3
	prefs.high_contrast_ui = true
	prefs.reduced_motion = true
	prefs.save()
	_check("existing presentation preference file is written separately from gameplay save", FileAccess.file_exists(UserPrefs.USER_PREFS_PATH))

func _run_read() -> void:
	var prefs := Globals.user_prefs as UserPrefs
	_check("fresh process loads the presentation preferences resource", prefs != null)
	if prefs == null:
		return
	_check("music mute and volume survive process restart", is_zero_approx(prefs.music_volume) and AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")))
	_check("SFX volume survives process restart", is_equal_approx(prefs.sfx_volume, 0.65) and not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
	_check("language choice survives process restart", prefs.language == str(Const.LANGUAGES[0]) and Globals.get_selected_language() == str(Const.LANGUAGES[0]))
	_check("text scale survives process restart", is_equal_approx(prefs.ui_text_scale, 1.3))
	_check("high contrast survives process restart", prefs.high_contrast_ui)
	_check("reduced motion survives process restart", prefs.reduced_motion)

func _finish() -> void:
	print("W4_PREFS_RESULT mode=", mode, " passed=", passed, " failed=", failures.size())
	get_tree().quit(0 if failures.is_empty() else 2)
