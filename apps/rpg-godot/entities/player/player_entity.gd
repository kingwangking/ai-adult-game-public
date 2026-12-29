## This script is attached to the Player node and is specifically designed to represent player entities in the game.
## The Player node serves as the foundation for creating main playable characters.
class_name PlayerEntity
extends CharacterEntity

@export_group("States")
@export var on_transfer_start: State ## State to enable when player starts transfering.
@export var on_transfer_end: State ## State to enable when player ends transfering.

var player_id: int = 1 ## A unique id that is assigned to the player on creation. Player 1 will have player_id = 1 and each additional player will have an incremental id, 2, 3, 4, and so on.
var equipped = 0 ## The id of the weapon equipped by the player.
## Cultivation-resource adaptation; values are saved through DataPlayer.
var mana := 100.0
var max_mana := 100.0
var stamina := 100.0
var max_stamina := 100.0
var _disable_entity_request_id := 0
var _ephemeral_save_resource_baseline: Dictionary = {}

func _ready():
	super._ready()
	Globals.transfer_start.connect(func(): 
		on_transfer_start.enable()
	)
	Globals.transfer_complete.connect(func(): on_transfer_end.enable())
	Globals.destination_found.connect(func(destination_path): _move_to_destination(destination_path))
	receive_data(DataManager.get_player_data(player_id))

##Get the player data to save.
func get_data():
	var data = DataPlayer.new()
	var player_data = DataManager.get_player_data(player_id)
	if player_data:
		data = player_data
	var saved_hp := health_controller.hp
	var saved_mana := mana
	var saved_stamina := stamina
	if not _ephemeral_save_resource_baseline.is_empty():
		saved_hp = int(_ephemeral_save_resource_baseline.get("hp", saved_hp))
		saved_mana = float(_ephemeral_save_resource_baseline.get("mana", saved_mana))
		saved_stamina = float(_ephemeral_save_resource_baseline.get("stamina", saved_stamina))
	data.position = position
	data.facing = facing
	data.hp = clampi(saved_hp, 0, health_controller.max_hp)
	data.max_hp = health_controller.max_hp
	data.inventory = inventory.items if inventory else []
	data.equipped = equipped
	data.equipped_weapon = weapon
	data.max_mana = clampf(data.max_mana, 1.0, 100.0)
	data.mana = clampf(saved_mana, 0.0, data.max_mana)
	data.max_stamina = clampf(data.max_stamina, 1.0, 100.0)
	data.stamina = clampf(saved_stamina, 0.0, data.max_stamina)
	return data

## Temporary game modes can keep live values separate from durable Save data.
## This is cleared by the owner of the temporary session when it ends.
func set_ephemeral_save_resource_baseline(hp: int, current_mana: float, current_stamina: float) -> void:
	_ephemeral_save_resource_baseline = {
		"hp": clampi(hp, 0, health_controller.max_hp if health_controller != null else hp),
		"mana": clampf(current_mana, 0.0, max_mana),
		"stamina": clampf(current_stamina, 0.0, max_stamina),
	}

func clear_ephemeral_save_resource_baseline() -> void:
	_ephemeral_save_resource_baseline.clear()

##Handle the received player data (from a save file or when moving to another level).
func receive_data(data):
	if data:
		global_position = data.position
		facing = data.facing
		health_controller.max_hp = data.max_hp
		health_controller.hp = data.hp
		if inventory:
			inventory.items = data.inventory
		equipped = data.equipped
		max_mana = clampf(float(data.max_mana), 1.0, 100.0)
		mana = clampf(float(data.mana), 0.0, max_mana)
		max_stamina = clampf(float(data.max_stamina), 1.0, 100.0)
		stamina = clampf(float(data.stamina), 0.0, max_stamina)
		# Saves created before equipped_weapon existed continue using the weapon
		# authored in the scene. New saves restore the selected weapon resource.
		if data.equipped_weapon != null:
			weapon = data.equipped_weapon

func _move_to_destination(destination_path: String):
	if !destination_path:
		return
	var destination = get_tree().root.get_node(destination_path)
	if !destination:
		return
	var direction = facing
	if destination is Transfer and destination.direction:
		direction = destination.direction.to_vector
	# The incoming player was instantiated from the outgoing position before
	# destination_found fired. Move the live instance as well as its save record.
	global_position = destination.global_position
	facing = direction
	DataManager.save_player_data(player_id, {
		position = destination.global_position,
		facing = direction
	})

func disable_entity(value: bool, delay = 0.0):
	_disable_entity_request_id += 1
	var request_id := _disable_entity_request_id
	await get_tree().create_timer(delay).timeout
	# StateMachine death enter/exit both schedule this method. Only the latest
	# requested state may apply after the timer, or a stale death callback can
	# disable controls after Host recovery has already restored them.
	if request_id != _disable_entity_request_id or not is_instance_valid(self):
		return
	stop()
	input_enabled = !value
