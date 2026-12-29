extends Node
## Continue-path regression for equipment selected through the existing Inventory signal.

var passed: int = 0
var failed: Array[String] = []

func check(label: String, ok: bool) -> void:
	if ok:
		passed += 1
		print("FRM_EQUIP_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_EQUIP_FAIL " + label)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://frm-equipment-continue.tres"
	var path: String = SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var data_manager: Node = get_tree().root.get_node_or_null("DataManager")
	check("existing DataManager autoload is active", data_manager != null)
	if data_manager == null:
		_finish()
		return
	data_manager.call("reset_file_data")
	var save_owner: SaveFileManager = data_manager.call("get_file_data")
	save_owner.game_data = DataGame.new()

	var player_scene := load("res://entities/player/player.tscn") as PackedScene
	check("existing playable Player scene loads", player_scene != null)
	if player_scene == null:
		_finish()
		return
	var first_player := player_scene.instantiate() as PlayerEntity
	get_tree().root.add_child(first_player)
	await get_tree().process_frame
	var selected_weapon := DataWeapon.new()
	selected_weapon.resource_name = "FRM persistence test weapon"
	selected_weapon.power = 11
	var stack := ContentItem.new()
	stack.item = selected_weapon
	stack.quantity = 1
	first_player.inventory.items.append(stack)
	first_player.inventory.equip_weapon.emit(selected_weapon)
	check("weapon selection uses the original Inventory equip signal", first_player.weapon == selected_weapon)
	save_owner.player_data[1] = first_player.get_data()
	check("selected weapon is included in the existing player save snapshot",
		save_owner.player_data[1].equipped_weapon == selected_weapon)
	check("native SaveFileManager persists the player snapshot", save_owner.write_save_file() == OK)

	var loaded := SaveFileManager.load_save_file() as SaveFileManager
	check("Continue loads an exported DataWeapon resource", loaded != null
		and loaded.player_data.get(1) != null
		and loaded.player_data[1].equipped_weapon != null
		and loaded.player_data[1].equipped_weapon.resource_name == "FRM persistence test weapon")
	first_player.queue_free()
	await get_tree().process_frame
	var continued_player := player_scene.instantiate() as PlayerEntity
	get_tree().root.add_child(continued_player)
	await get_tree().process_frame
	continued_player.receive_data(loaded.player_data[1])
	check("new PlayerEntity restores selected weapon on Continue",
		continued_player.weapon != null
		and continued_player.weapon.resource_name == "FRM persistence test weapon"
		and continued_player.hit_box.hp_change == -11)
	continued_player.queue_free()
	await get_tree().process_frame

	var legacy_player := player_scene.instantiate() as PlayerEntity
	get_tree().root.add_child(legacy_player)
	await get_tree().process_frame
	var scene_default_weapon: DataWeapon = legacy_player.weapon
	legacy_player.receive_data(DataPlayer.new())
	check("older saves with no weapon snapshot preserve the scene default",
		legacy_player.weapon == scene_default_weapon)
	legacy_player.queue_free()
	await get_tree().process_frame
	await _test_default_resource_reload()
	_finish()

func _test_default_resource_reload() -> void:
	var previous_test_path := SaveFileManager.test_save_file_path
	SaveFileManager.test_save_file_path = "user://frm-save-default-readback.tres"
	var path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var shared_weapon := load("res://items/weapons/sword_1.tres") as DataWeapon
	var first_save := SaveFileManager.new()
	first_save.game_data = DataGame.new()
	first_save.game_data.quest_state = {"cache_readback": {"status": "completed"}}
	first_save.nps_activations = {"cache_readback": {"status": "committed"}}
	var nondefault_player := DataPlayer.new()
	nondefault_player.hp = 43
	nondefault_player.max_hp = 100
	nondefault_player.experience = 73
	nondefault_player.mana = 37.5
	nondefault_player.max_mana = 100.0
	nondefault_player.stamina = 24.42499
	nondefault_player.max_stamina = 100.0
	nondefault_player.equipped_weapon = shared_weapon
	var weapon_stack := ContentItem.new()
	weapon_stack.item = shared_weapon
	weapon_stack.quantity = 1
	nondefault_player.inventory = [weapon_stack]
	first_save.player_data[1] = nondefault_player
	var first_write := first_save.write_save_file()
	check("ResourceSaver writes nondefault HP, mana, and stamina through the isolated SaveFileManager path",
		shared_weapon != null and first_write == OK and FileAccess.file_exists(path))
	if first_write != OK or shared_weapon == null:
		SaveFileManager.test_save_file_path = previous_test_path
		_finish_test_save(path)
		return
	var first_read := SaveFileManager.load_save_file() as SaveFileManager
	var first_read_player := first_read.player_data.get(1) as DataPlayer if first_read != null else null
	check("first same-process read captures the written nondefault resource values",
		first_read_player != null and first_read_player.hp == 43
		and is_equal_approx(first_read_player.mana, 37.5)
		and is_equal_approx(first_read_player.stamina, 24.42499))
	if first_read_player == null:
		SaveFileManager.test_save_file_path = previous_test_path
		_finish_test_save(path)
		return
	var cached_old_graph := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE) as SaveFileManager
	var cached_old_player := cached_old_graph.player_data.get(1) as DataPlayer if cached_old_graph != null else null
	check("old REPLACE cache graph is held before overwriting the same player subresource",
		cached_old_player != null and cached_old_player.hp == 43
		and is_equal_approx(cached_old_player.mana, 37.5)
		and is_equal_approx(cached_old_player.stamina, 24.42499))

	# Reuse the exact SaveFileManager/DataPlayer/ContentItem graph so the second
	# ResourceSaver write exercises the same inline subresource IDs.
	nondefault_player.hp = 100
	nondefault_player.mana = 100.0
	nondefault_player.stamina = 100.0
	var second_write := first_save.write_save_file()
	var serialized := FileAccess.get_file_as_string(path) if second_write == OK else ""
	check("ResourceSaver omits default mana and stamina while saving default HP",
		second_write == OK and not _has_serialized_property(serialized, "mana")
		and not _has_serialized_property(serialized, "stamina")
		and _has_serialized_property(serialized, "hp"))
	var second_read := SaveFileManager.load_save_file() as SaveFileManager
	var second_read_player := second_read.player_data.get(1) as DataPlayer if second_read != null else null
	check("second same-process SaveFileManager read returns defaults instead of stale cached values",
		second_read != null and second_read != first_read and second_read != cached_old_graph
		and second_read_player != null
		and second_read_player.hp == 100
		and is_equal_approx(second_read_player.mana, 100.0)
		and is_equal_approx(second_read_player.stamina, 100.0))
	check("new load does not mutate the already-read nondefault save object",
		first_read_player.hp == 43 and is_equal_approx(first_read_player.mana, 37.5)
		and is_equal_approx(first_read_player.stamina, 24.42499)
		and cached_old_player != null and cached_old_player.hp == 43
		and is_equal_approx(cached_old_player.mana, 37.5)
		and is_equal_approx(cached_old_player.stamina, 24.42499))
	var loaded_weapon: DataWeapon = second_read_player.inventory[0].item as DataWeapon \
		if second_read_player != null and not second_read_player.inventory.is_empty() else null
	check("fresh save graph reuses the authored external Item resource",
		loaded_weapon == shared_weapon and second_read_player.equipped_weapon == shared_weapon)
	check("quest, NPS receipt, experience, and item facts survive both writes unchanged",
		second_read != null and second_read.game_data != null and second_read_player != null
		and second_read.game_data.quest_state.get("cache_readback", {}).get("status") == "completed"
		and second_read.nps_activations.get("cache_readback", {}).get("status") == "committed"
		and second_read_player.experience == 73
		and second_read_player.inventory.size() == 1 and second_read_player.inventory[0].quantity == 1)
	SaveFileManager.test_save_file_path = previous_test_path
	_finish_test_save(path)

func _has_serialized_property(source: String, property_name: String) -> bool:
	for line in source.split("\n"):
		if line.strip_edges().begins_with(property_name + " ="):
			return true
	return false

func _finish_test_save(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _finish() -> void:
	print("FRM_EQUIP_RESULT passed=", passed, " failed=", failed.size())
	get_tree().quit(0 if failed.is_empty() else 2)
