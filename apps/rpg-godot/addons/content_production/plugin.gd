@tool
extends EditorPlugin
var _dock: VBoxContainer
var _batch: LineEdit
var _output: RichTextLabel
var _errors: ItemList
var _report: Dictionary = {}
var _preview_pid := -1
var _preview_cancel := ""

func _enter_tree() -> void:
	_dock = VBoxContainer.new()
	_dock.name = "Content Production"
	_batch = LineEdit.new()
	_batch.placeholder_text = "res://content/production/type-engine/b1.tres"
	_batch.text = _batch.placeholder_text
	_dock.add_child(_batch)
	for item in [["Use selected batch", _use_selected], ["Validate batch", _validate], ["Open resource", _open], ["Preview (isolated Save)", _preview], ["Stop preview", _stop_preview], ["Selected resource impact", _impact]]:
		var button := Button.new()
		button.text = item[0]
		button.clip_text = true
		button.tooltip_text = item[0]
		button.pressed.connect(item[1])
		_dock.add_child(button)
	_errors = ItemList.new()
	_errors.custom_minimum_size = Vector2(220, 140)
	_errors.item_activated.connect(_open_error)
	_dock.add_child(_errors)
	_output = RichTextLabel.new()
	_output.custom_minimum_size = Vector2(220, 180)
	_output.fit_content = false
	_output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dock.add_child(_output)
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, _dock)

func _exit_tree() -> void:
	_stop_preview()
	remove_control_from_docks(_dock)
	_dock.queue_free()

func _use_selected() -> void:
	_batch.text = EditorInterface.get_selected_paths()[0] if not EditorInterface.get_selected_paths().is_empty() else ""

func _open() -> void:
	if ResourceLoader.exists(_batch.text): EditorInterface.edit_resource(load(_batch.text))

func _validate() -> void:
	var evidence := ProjectSettings.globalize_path("user://content-editor/%d" % Time.get_ticks_usec())
	var output: Array = []
	var code := OS.execute("pwsh", ["-NoProfile", "-File", ProjectSettings.globalize_path("res://tools/content/Invoke-ContentAuthor.ps1"), "-GodotExe", OS.get_executable_path(), "-ProjectPath", ProjectSettings.globalize_path("res://"), "-EvidenceRoot", evidence, "-Action", "validate-batch", "-Source", _batch.text], output, true, false)
	var receipt: Variant = JSON.parse_string(FileAccess.get_file_as_string(evidence.path_join("result.json"))) if FileAccess.file_exists(evidence.path_join("result.json")) else null
	_report = receipt.get("result", {}) if receipt is Dictionary else {}
	_errors.clear()
	for error: Dictionary in _report.get("errors", []):
		_errors.add_item("%s · %s · %s" % [error.code, error.resource_path, error.field])
	_output.text = "%s · %d errors · %d warnings\nReceipt: %s" % ["PASS" if code == 0 and _report.get("ok", false) else "FAILED", _report.get("errors", []).size(), _report.get("warnings", []).size(), evidence]
	if _report.is_empty(): _output.text += "\n" + str(output)

func _impact() -> void:
	var selected := EditorInterface.get_selected_paths()
	if selected.is_empty(): return
	var reverse: Dictionary = _report.get("reverse_dependencies", {})
	var seen: Dictionary = {}
	var queue: Array = [selected[0]]
	while not queue.is_empty():
		var path: String = queue.pop_front()
		if seen.has(path): continue
		seen[path] = true
		queue.append_array(reverse.get(path, []))
	_output.text = "Impact within the last validated batch:\n" + "\n".join(seen.keys())

func _open_error(index: int) -> void:
	var errors: Array = _report.get("errors", [])
	if index < errors.size():
		var path := str(errors[index].resource_path)
		if ResourceLoader.exists(path): EditorInterface.edit_resource(load(path))

func _preview() -> void:
	if _preview_pid > 0 and OS.is_process_running(_preview_pid):
		_output.text = "This preview is still running. Close its game window before launching another."
		return
	_validate()
	if not _report.get("ok", false): return
	var batch := load(_batch.text)
	var entries: Variant = batch.get("entry_scenes")
	if not entries is Array or entries.is_empty():
		_output.text += "\nNo entry scene declared."
		return
	var preview_root := ProjectSettings.globalize_path("user://content-preview/%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(preview_root.get_base_dir())
	_preview_cancel = preview_root + ".cancel"
	_preview_pid = OS.create_process("pwsh", ["-NoProfile", "-File", ProjectSettings.globalize_path("res://tools/content/Invoke-ContentPreview.ps1"), "-GodotExe", OS.get_executable_path(), "-ProjectPath", ProjectSettings.globalize_path("res://"), "-Scene", entries[0], "-EvidenceRoot", preview_root, "-CancellationFile", _preview_cancel], false)

func _stop_preview() -> void:
	if _preview_cancel.is_empty(): return
	var cancel := FileAccess.open(_preview_cancel, FileAccess.WRITE)
	if cancel != null:
		cancel.store_string("cancel requested by owning editor plugin")
		cancel.close()
