class_name UserPrefs extends Resource

@export_range(0, 1, .05) var music_volume: float = 1.0
@export_range(0, 1, .05) var sfx_volume: float = 1.0
@export var language: String = ""
## Presentation-only preferences; these stay outside gameplay SaveFileManager data.
@export_range(0.9, 1.4, 0.05) var ui_text_scale: float = 1.0
@export var high_contrast_ui: bool = false
@export var reduced_motion: bool = false

const USER_PREFS_PATH: String = "user://user_prefs.tres"

func save() -> void:
	ResourceSaver.save(self, USER_PREFS_PATH)
	
static func load_or_create() -> UserPrefs:
	var res: UserPrefs
	if FileAccess.file_exists(USER_PREFS_PATH):
		res = load(USER_PREFS_PATH) as UserPrefs
	else:
		res = UserPrefs.new()
	return res
