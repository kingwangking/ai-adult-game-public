# Save/load owner for native RPG game. NPS receipts share THIS save resource.
extends Resource
class_name SaveFileManager

@export var nodes_data: Dictionary[String, Variant] = {}
@export var player_data: Dictionary[int, DataPlayer] = {}
@export var game_data: DataGame = null
@export var nps_activations: Dictionary = {}
## Optional presentation-only cursors. Missing in old saves; never used as Canon.
@export var nps_presentations: Dictionary = {}

## Test-only override: never touch the actual player save in process tests.
static var test_save_file_path: String = ""

func write_presentation_checkpoint(event_id: String, snapshot: Dictionary) -> Error:
    if event_id.is_empty() or not _presentation_value_is_safe(snapshot, 0) or var_to_bytes(snapshot).size() > 4096:
        return ERR_INVALID_DATA
    var previous := nps_presentations.duplicate(true)
    if snapshot.is_empty():
        nps_presentations.erase(event_id)
    else:
        nps_presentations[event_id] = snapshot.duplicate(true)
    var result := write_save_file()
    if result != OK:
        nps_presentations = previous
    return result

static func _presentation_value_is_safe(value: Variant, depth: int) -> bool:
    if depth > 8:
        return false
    if value is Dictionary:
        for key in value:
            if not key is String or not _presentation_value_is_safe(value[key], depth + 1):
                return false
        return true
    if value is Array:
        for member in value:
            if not _presentation_value_is_safe(member, depth + 1):
                return false
        return true
    return typeof(value) in [TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING]

## Save to same-directory temp then atomically replace the target if supported.
## Returns actual persist status: callers must NOT issue receipts on failure.
func write_save_file() -> Error:
    var path: String = get_save_file_path()
    var pending: String = path.get_basename() + ".pending." + path.get_extension()
    var status: Error = ResourceSaver.save(self, pending)
    if status != OK:
        return status
    status = DirAccess.rename_absolute(ProjectSettings.globalize_path(pending), ProjectSettings.globalize_path(path))
    if status != OK:
        DirAccess.remove_absolute(ProjectSettings.globalize_path(pending))
    return status

static func save_file_exists() -> bool:
    return FileAccess.file_exists(get_save_file_path())

## The game currently uses one durable journey slot for manual and Host saves.
## Keep the status copy identical across the title and in-game save surfaces.
static func get_save_slot_status_copy() -> String:
    var key := "SAVE_SLOT_STATUS_WRITTEN" if save_file_exists() else "SAVE_SLOT_STATUS_EMPTY"
    return TranslationServer.translate(key)

static func load_save_file() -> Resource:
    var path: String = get_save_file_path()
    if ResourceLoader.exists(path):
        # A serialized default may be omitted. REPLACE reuses cached subresources
        # and can retain their old nondefault values (e.g. stamina 24 -> 100).
        # Read a fresh save graph; keep external authored assets on normal reuse.
        return ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
    return SaveFileManager.new()

static func get_save_file_path() -> String:
    if not test_save_file_path.is_empty() and OS.is_debug_build():
        return test_save_file_path
    var extension: String = ".tres" if OS.is_debug_build() else ".res"
    return Const.SAVE_FILE_BASE_PATH + extension
