# Takes care of loading or creating a new save game and provides appropriate
# resources to the user interface and the entity.
extends Node

# We always keep a reference to the SaveFileManager resource here to prevent it from unloading.
var _file: SaveFileManager
# The method name to call on nodes that need to receive data from the save file.
const RECEIVE_DATA_METHOD = "receive_data"
# The method name to call on nodes that need to provide data to the save file.
const GET_DATA_METHOD = "get_data"

signal game_saved
signal game_loaded

func _ready():
	reset_file_data()

func get_file_data():
	return _file

## Called when starting a new game.
func reset_file_data():
	_file = SaveFileManager.new()

## Called when loading a game.
func load_file_data():
	_file = SaveFileManager.load_save_file()

func get_player_data(player_id: int):
	# Player IDs are dictionary keys, not contiguous array indexes.
	return _file.player_data.get(player_id) if _file != null else null

func get_node_data(path: String):
	var nodes_data = get_file_data().nodes_data if _file else null
	if nodes_data and path in nodes_data:
		return nodes_data[path]
	return null

## Used to save nodes state data of the level and players data before removing the level.
func save_level_data():
	_save_nodes_data()

## Used to load nodes state data of the level when entering a level.
func load_level_data():
	_load_nodes_data()

func load_game() -> void:
	print("loading...")
	load_file_data()
	_load_game_data()
	game_loaded.emit()

func save_game() -> Error:
	if not get_tree().get_nodes_in_group("frm_invalid_world").is_empty():
		push_warning("Game save rejected while a map failed to initialize")
		return ERR_UNAVAILABLE
	print("saving...")
	_save_game_data()
	_save_nodes_data()
	var result: Error = get_file_data().write_save_file()
	if result == OK:
		game_saved.emit()
	else:
		push_error("Game save failed: %s" % [error_string(result)])
	return result

func _load_game_data():
	if !get_file_data().game_data:
		return
	var current_level = Globals.get_current_level()
	if current_level and get_file_data().game_data.level != current_level.scene_file_path or !current_level:
		Globals.load_last_saved_level()

func _load_nodes_data():
	var nodes_data: Dictionary = get_file_data().nodes_data if get_file_data() != null else {}
	for node: Node in _get_save_nodes():
		if node is not PlayerEntity:
			var path := String(node.get_path())
			var has_saved_data := nodes_data.has(path)
			var node_data = nodes_data[path] if has_saved_data else null
			# Explicit null is malformed StateMachine data, not a missing-entry default.
			if not (node is StateMachine and has_saved_data) and !node_data and node.has_method(GET_DATA_METHOD):
				node_data = node.call(GET_DATA_METHOD)
			if node.has_method(RECEIVE_DATA_METHOD):
				node.call(RECEIVE_DATA_METHOD, node_data)

func _save_nodes_data():
	for node: Node in _get_save_nodes():
		if node != null and node.has_method(GET_DATA_METHOD):
			# Check if the node is a player entity. Player's data is handled differently.
			if node is PlayerEntity:
				var path = node.player_id
				get_file_data().player_data[path] = node.call(GET_DATA_METHOD)
			else:
				var path = String(node.get_path())
				if node is StateMachine and node.saved_state_rejected:
					# Preserve the untrusted payload so Save→Continue cannot replace it
					# with the StateMachine's default and re-enable a one-shot reward.
					continue
				get_file_data().nodes_data[path] = node.call(GET_DATA_METHOD)

func save_player_data(player_id: int, data: Dictionary):
	var player_data: DataPlayer = get_player_data(player_id)
	if player_data:
		for key in data.keys():
			player_data[key] = data[key]

func _save_game_data():
	get_file_data().game_data = _get_game_data()

func _get_game_data():
	# Preserve the original saved quest and personal NPC state when saving level.
	var game_data: DataGame = get_file_data().game_data
	if game_data == null:
		game_data = DataGame.new()
	var level: Node = Globals.get_current_level()
	if level != null:
		game_data.level = level.scene_file_path
	return game_data

func _get_save_nodes():
	var nodes: Array[Node] = get_tree().get_nodes_in_group(Const.GROUP.SAVE)
	return nodes
