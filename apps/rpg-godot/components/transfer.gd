@icon("res://icons/Transfer.svg")
extends Node2D
##Transfers an entity to a different level or position.
class_name Transfer

signal transfer_failed(content_path: String)

@export_file("*.tscn") var level_path = "" ## Leave empty to transfer inside the same level.
@export var destination_name: String = "" ## The name of the destnation. NOTE: destination must be in the "destination" group.
@export_category("Destination settings")
## Force the player to face this direction upon arriving to this destination. [br]
## Leave empty to keep the same facing direction.
@export var direction: Direction

var _load_start_callback: Callable
var _scene_added_callback: Callable
var _load_failed_callback: Callable
var _outgoing_level: Level
var _previous_destination_name := ""
var _previous_player_id := 0
var _transfer_started := false

func _exit_tree() -> void:
	_disconnect_scene_manager_callbacks()

func _complete_transfer(incoming_scene):
	_check_transfer(incoming_scene)
	Globals.transfer_complete.emit()

func transfer(params):
	var entity: CharacterEntity = params["entity"]
	if entity is PlayerEntity and level_path:
		_transfer_to_level(entity, level_path)
	elif entity and destination_name:
		_transfer_to_position(entity)

func _transfer_to_level(player, scene_to_load):
	if SceneManager._loading_in_progress:
		push_warning("%s: transfer rejected while another scene is loading" % [get_path()])
		return
	var current_level: Level = Globals.get_current_level()
	if current_level:
		_outgoing_level = current_level
		_previous_destination_name = current_level.destination_name
		_previous_player_id = current_level.player_id
		_transfer_started = false
		_connect_scene_manager_callbacks()
		current_level.receive_data({
			destination_name = destination_name,
			player_id = player.player_id
		})
		DataManager.save_level_data()
		SceneManager.swap_scenes(
			scene_to_load,
			current_level.get_parent(),
			current_level,
			Const.TRANSITION.FADE_TO_BLACK
		)

func _connect_scene_manager_callbacks() -> void:
	_disconnect_scene_manager_callbacks()
	_load_start_callback = Callable(self, "_on_scene_load_start")
	_scene_added_callback = Callable(self, "_on_scene_added")
	_load_failed_callback = Callable(self, "_on_scene_load_failed")
	SceneManager.load_start.connect(_load_start_callback, CONNECT_ONE_SHOT)
	SceneManager.scene_added.connect(_scene_added_callback, CONNECT_ONE_SHOT)
	SceneManager._content_invalid.connect(_load_failed_callback, CONNECT_ONE_SHOT)
	SceneManager._content_failed_to_load.connect(_load_failed_callback, CONNECT_ONE_SHOT)

func _disconnect_scene_manager_callbacks() -> void:
	if _load_start_callback.is_valid() and SceneManager.load_start.is_connected(_load_start_callback):
		SceneManager.load_start.disconnect(_load_start_callback)
	if _scene_added_callback.is_valid() and SceneManager.scene_added.is_connected(_scene_added_callback):
		SceneManager.scene_added.disconnect(_scene_added_callback)
	if _load_failed_callback.is_valid():
		if SceneManager._content_invalid.is_connected(_load_failed_callback):
			SceneManager._content_invalid.disconnect(_load_failed_callback)
		if SceneManager._content_failed_to_load.is_connected(_load_failed_callback):
			SceneManager._content_failed_to_load.disconnect(_load_failed_callback)
	_load_start_callback = Callable()
	_scene_added_callback = Callable()
	_load_failed_callback = Callable()

func _on_scene_load_start(_loading_screen) -> void:
	_transfer_started = true
	Globals.transfer_start.emit()

func _on_scene_added(incoming_scene: Node, _loading_screen) -> void:
	_complete_transfer(incoming_scene)
	_clear_transfer_handoff()
	_disconnect_scene_manager_callbacks()

func _on_scene_load_failed(content_path: String) -> void:
	if is_instance_valid(_outgoing_level):
		_outgoing_level.destination_name = _previous_destination_name
		_outgoing_level.player_id = _previous_player_id
		DataManager.save_level_data()
	transfer_failed.emit(content_path)
	if _transfer_started:
		_transfer_started = false
		Globals.transfer_complete.emit()
	_clear_transfer_handoff()
	_disconnect_scene_manager_callbacks()

func _clear_transfer_handoff() -> void:
	_outgoing_level = null
	_previous_destination_name = ""
	_previous_player_id = 0
	_transfer_started = false

func _transfer_to_position(entity):
	Globals.transfer_start.emit()
	var destination = Globals.get_destination(destination_name)
	if destination:
		entity.global_position = destination.global_position
		if destination is Transfer and destination.direction:
			entity.facing = destination.direction.to_vector
	else:
		push_warning("%s: destination %s not found!" % [get_path(), destination])
	await get_tree().create_timer(0.5).timeout
	Globals.transfer_complete.emit()

func _check_transfer(incoming_scene):
	if incoming_scene is not Level:
		return
	var current_level: Level = incoming_scene
	var level_data = current_level.get_data()
	if not level_data or level_data.destination_name != destination_name:
		return
	var arrival := current_level.find_child(destination_name, true, false)
	if arrival != null and arrival.is_in_group(Const.GROUP.DESTINATION):
		Globals.destination_found.emit(arrival.get_path())
