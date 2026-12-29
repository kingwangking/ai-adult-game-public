extends Node
var passed := 0
var failed := 0

func check(label: String, value: bool) -> void:
	if value:
		passed += 1
	else:
		failed += 1
		push_error("TYPE_MAP_FAIL " + label)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://type-map-composition.tres"
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()
	for expression in ["courtyard", "riverbank"]:
		var world := (load("res://content/production/maps/frm/content-map-a.tscn") as PackedScene).instantiate() as FRMContentMap
		world.map_profile = world.map_profile.duplicate(true) as FRMContentMapProfile
		world.map_profile.presentation_scene = load("res://content/production/type-engine/presentation/%s.tscn" % expression) as PackedScene
		world.map_profile.art_source_map_id = &"no_legacy_enum_required"
		check("custom scene independent from legacy ID", world.map_profile.validation_error().is_empty())
		get_tree().root.add_child(world)
		for index in range(12):
			await get_tree().process_frame
		check("custom expression mounted", world.get_node_or_null("Layers/ContentPresentation/OldChest") is Sprite2D)
		check("legacy renderer hidden", not world.map_art.visible)
		check("collision retained", world.get_node_or_null("ContentMap_WallA") is StaticBody2D)
		check("arrival retained", world.get_node_or_null("Transfers/ContentMapArrivalA") != null)
		var player := Globals.get_player(1) as PlayerEntity
		check("normal player bound", player != null and player.input_enabled)
		world.queue_free()
		for index in range(5):
			await get_tree().process_frame
	SaveFileManager.test_save_file_path = ""
	print("TYPE_MAP_COMPOSITION_RESULT passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 1)
