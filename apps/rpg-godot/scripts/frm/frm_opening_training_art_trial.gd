extends Node
## Private, opt-in visual trial for the CH0005–CH0009 training Level.
## Source plates remain outside the project; any rejected asset leaves the
## existing code-drawn Valley map untouched.

const ENABLE_ENVIRONMENT_VARIABLE := "FRM_OPENING_TRAINING_ART_TRIAL"
const ROOT_ENVIRONMENT_VARIABLE := "FRM_OPENING_TRAINING_ART_ROOT"
const INK_RELATIVE_PATH := "ink.png"
const INK_SHA256 := "21e943d25e3c2c216b8474096b0132e95fe723c90a93b4538a0dc017c3647b66"
const SOURCE_IMAGE_SIZE := Vector2i(1536, 864)
const MAP_IMAGE_SCALE := Vector2(2.0 / 3.0, 2.0 / 3.0)
const VALLEY_MAP_ID := "frm_map_shenshou_valley"
const TRAINING_ENTRY_PATH := "Transfers/ValleyFromTrial"
const TRAINING_ENTRY_POSITION := Vector2(190.0, 455.0)
const PRIVATE_TRIAL_LOADER := preload("res://scripts/frm/reuse/frm_private_art_trial_loader.gd")

var _activation_attempted := false


func prepare_before_transfer() -> void:
	if _activation_attempted:
		return
	_activation_attempted = true
	_try_enable_trial()


func _try_enable_trial() -> void:
	if OS.get_environment(ENABLE_ENVIRONMENT_VARIABLE) != "1":
		print("FRM_OPENING_TRAINING_ART_DISABLED reason=explicit_private_trial_flag_required fallback=code_drawn_map")
		return
	# The shared renderer gives the modular valley precedence over the ink plate.
	# Never attach ink-specific obstacles or relocate arrival behind that renderer.
	if OS.get_environment("FRM_FOUR_MAP_ART_TRIAL") == "1" and OS.get_environment("FRM_VALLEY_MODULAR_ART_TRIAL") == "1":
		print("FRM_OPENING_TRAINING_ART_REJECTED reason=conflicting_modular_valley_trial fallback=existing_map_and_entry")
		return
	var level := get_parent()
	if level == null or not level.is_inside_tree() or str(level.get("map_id")) != VALLEY_MAP_ID:
		print("FRM_OPENING_TRAINING_ART_REJECTED reason=unexpected_level fallback=code_drawn_map")
		return
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.y <= 0.0 or absf(viewport_size.x / viewport_size.y - 16.0 / 9.0) > 0.01:
		print("FRM_OPENING_TRAINING_ART_REJECTED reason=viewport_not_16_9 size=%s fallback=code_drawn_map" % str(viewport_size))
		return
	var root := OS.get_environment(ROOT_ENVIRONMENT_VARIABLE).strip_edges()
	if root.is_empty():
		print("FRM_OPENING_TRAINING_ART_REJECTED reason=private_root_missing fallback=code_drawn_map")
		return
	var ink := PRIVATE_TRIAL_LOADER.load_enabled_png(
		ENABLE_ENVIRONMENT_VARIABLE, INK_RELATIVE_PATH, INK_SHA256, SOURCE_IMAGE_SIZE, root
	)
	if ink == null:
		push_warning("Opening training ink trial failed byte/size validation; keeping the code-drawn map")
		print("FRM_OPENING_TRAINING_ART_REJECTED asset=ink reason=sha_size_or_decode fallback=code_drawn_map")
		return
	var map_art := level.get_node_or_null("Layers/FRMMapArt")
	if map_art == null or not map_art.has_method("set_internal_valley_trial_texture"):
		print("FRM_OPENING_TRAINING_ART_REJECTED reason=map_art_unavailable fallback=code_drawn_map")
		return
	var entry := level.get_node_or_null(TRAINING_ENTRY_PATH) as Marker2D
	if entry == null:
		print("FRM_OPENING_TRAINING_ART_REJECTED reason=authored_training_entry_missing fallback=code_drawn_map")
		return
	map_art.call("set_internal_valley_trial_texture", ink)
	# The source plate shows the bamboo at the former (84,455) arrival. Move the
	# destination only after the exact private plate has passed validation.
	entry.position = TRAINING_ENTRY_POSITION
	_mount_trial_collision(level)
	print("FRM_OPENING_TRAINING_ART_ACTIVE ink_sha256=%s source_size=%s map_size=1024x576 entry=%s scope=INTERNAL_ONLY/AUTHORING_PREVIEW mode=visual_background_only collision=training_local_house_beds_spring_and_existing_world_bounds" % [INK_SHA256, str(SOURCE_IMAGE_SIZE), str(entry.position)])


func _mount_trial_collision(level: Node) -> void:
	# D01's house, three cultivation beds, and stone-ringed spring are painted
	# landmarks. Keep each corresponding gameplay surface solid only while this
	# private visual trial is active; all points use FRMMapArt's 1024x576 space.
	_add_solid_polygon(level, "OpeningTrainingHouseCollision", [
		[Vector2(96, 158), Vector2(310, 158), Vector2(310, 340), Vector2(96, 340)],
		[Vector2(350, 158), Vector2(400, 158), Vector2(400, 323), Vector2(350, 323)],
		[Vector2(310, 158), Vector2(350, 158), Vector2(350, 236), Vector2(310, 236)],
	])
	_add_solid_polygon(level, "OpeningTrainingHerbBedLeftCollision", [
		[Vector2(447, 284), Vector2(664, 278), Vector2(675, 334), Vector2(458, 340)],
	])
	_add_solid_polygon(level, "OpeningTrainingHerbBedMiddleCollision", [
		[Vector2(589, 309), Vector2(808, 299), Vector2(817, 382), Vector2(600, 389)],
	])
	_add_solid_polygon(level, "OpeningTrainingHerbBedRightCollision", [
		[Vector2(744, 320), Vector2(986, 303), Vector2(997, 411), Vector2(742, 419)],
	])
	_add_solid_polygon(level, "OpeningTrainingSpringCollision", [
		[Vector2(321, 444), Vector2(338, 420), Vector2(378, 405), Vector2(430, 397),
			Vector2(485, 396), Vector2(535, 405), Vector2(579, 423), Vector2(608, 445),
			Vector2(600, 472), Vector2(562, 490), Vector2(506, 502), Vector2(437, 505),
			Vector2(378, 495), Vector2(338, 477)],
	])
	var entry := level.get_node_or_null(TRAINING_ENTRY_PATH) as Marker2D
	var entry_position := entry.position if entry != null else Vector2.ZERO
	print("FRM_OPENING_TRAINING_ART_COLLISION_ACTIVE scope=training_level_only shapes=house+3_beds+spring entry=%s targets=mo_intro,formula_instruction,formula_session,herbs" % str(entry_position))


func _add_solid_polygon(level: Node, body_name: String, polygons: Array) -> void:
	var body := StaticBody2D.new()
	body.name = body_name
	body.collision_layer = 1
	body.collision_mask = 0
	for points: Array in polygons:
		var shape := CollisionPolygon2D.new()
		shape.build_mode = CollisionPolygon2D.BUILD_SOLIDS
		shape.polygon = PackedVector2Array(points)
		body.add_child(shape)
	level.add_child(body)
