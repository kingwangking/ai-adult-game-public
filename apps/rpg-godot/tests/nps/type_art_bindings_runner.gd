extends Node
var passed := 0
var failed := 0

func _active_audio() -> int:
	var count := 0
	for kind: String in ["AudioStreamPlayer", "AudioStreamPlayer2D", "AudioStreamPlayer3D"]:
		for player in get_tree().root.find_children("*", kind, true, false):
			if player.playing: count += 1
	return count

func _sample(phase: String, cycle: int) -> void:
	# Do not retain one growing Dictionary per sample inside the measured process.
	print("TYPE_ART_BINDING_LIFECYCLE_SAMPLE " + JSON.stringify({"phase": phase, "cycle": cycle, "nodes": get_tree().get_node_count(), "active_audio": _active_audio(), "memory_static_bytes": int(Performance.get_monitor(Performance.MEMORY_STATIC)), "objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)), "resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), "orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))}))

func check(label: String, condition: bool) -> void:
	if condition: passed += 1
	else:
		failed += 1
		push_error("ART_BINDING_FAIL " + label)

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var prior_root := OS.get_environment("OPENING_ART_ROOT")
	var prior_enabled := OS.get_environment("OPENING_ART_TRIAL")
	var root := ProjectSettings.globalize_path("user://art-binding-fixture")
	DirAccess.make_dir_recursive_absolute(root)
	var image := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color.CORNFLOWER_BLUE)
	var file := root.path_join("fixture.png")
	check("write isolated legal fixture", image.save_png(file) == OK)
	var source := FRMArtSource.new()
	source.source_id = &"art_binding_fixture"
	source.file_name = "fixture.png"
	source.sha256 = FileAccess.get_sha256(file)
	source.source_size = Vector2i(64, 64)
	OS.set_environment("OPENING_ART_ROOT", root)
	OS.set_environment("OPENING_ART_TRIAL", "1")
	check("typed source valid", source.validation_error().is_empty())
	var texture := source.load_enabled_texture()
	check("byte checked image actually loaded", texture != null and texture.get_size() == Vector2(64, 64))
	var good_sha := source.sha256
	source.sha256 = "0".repeat(64)
	check("wrong bytes reject", source.load_enabled_texture() == null)
	source.sha256 = good_sha
	source.source_size = Vector2i(63, 64)
	check("wrong dimensions reject", source.load_enabled_texture() == null)
	source.source_size = Vector2i(64, 64)
	for unsafe: String in ["../fixture.png", "/fixture.png", "C:/fixture.png", "a\\fixture.png", "a//fixture.png", "a/./fixture.png", "a/.. /fixture.png", "a./fixture.png", "a\t/fixture.png"]:
		source.file_name = unsafe
		check("unsafe path rejected " + unsafe, not source.validation_error().is_empty() and source.resolved_path().is_empty())
	source.file_name = "missing.png"
	check("missing image rejects", source.load_enabled_texture() == null)
	source.file_name = "fixture.png"
	source.source_scope = "OWNER_APPROVED"
	check("resource cannot grant approval", not source.validation_error().is_empty() and source.load_enabled_texture() == null)
	source.source_scope = "ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL"
	OS.set_environment("OPENING_ART_TRIAL", "")
	check("disabled trial keeps fallback", source.load_enabled_texture() == null)
	OS.set_environment("OPENING_ART_TRIAL", "1")
	var binding := FRMArtFrames.new()
	binding.source = source
	binding.frame_size = Vector2i(32, 32)
	binding.default_animation = &"walk"
	binding.required_animations = {&"walk": 2}
	binding.frames = SpriteFrames.new()
	binding.frames.remove_animation(&"default")
	binding.frames.add_animation(&"walk")
	for x in [0, 32]:
		var atlas := AtlasTexture.new()
		atlas.region = Rect2(x, 0, 32, 32)
		binding.frames.add_frame(&"walk", atlas)
	check("atlas recipe needs no private imported PNG", binding.validation_error().is_empty())
	var loaded := binding.load_enabled_frames()
	check("frames materialized", loaded != null)
	if loaded != null:
		var first := loaded.get_frame_texture(&"walk", 0) as AtlasTexture
		var second := loaded.get_frame_texture(&"walk", 1) as AtlasTexture
		check("all frames use the same checked image", first.atlas == second.atlas and first.atlas != null and first.atlas.get_size() == Vector2(64, 64))
	var atlas := binding.frames.get_frame_texture(&"walk", 1) as AtlasTexture
	atlas.region.position.x = 64
	check("atlas bounds reject before materialization", binding.validation_error().begins_with("atlas_invalid") and binding.load_enabled_frames() == null)
	atlas.region.position.x = 32
	binding.required_animations[&"walk"] = 3
	check("missing frame rejects", binding.validation_error().begins_with("animation_count_invalid"))
	binding.required_animations[&"walk"] = 2
	for name: String in ["home-walk", "town-idle"]:
		var actual := load("res://resources/art_bindings/%s-frames.tres" % name) as FRMArtFrames
		check("real consumer native recipe valid " + name, actual != null and actual.validation_error().is_empty())
	# Repeated outputs must not modify the shared source recipe or retain nodes/audio.
	var before := get_tree().get_node_count()
	var audio_before := _active_audio()
	_sample("components_baseline", -1)
	for cycle in range(20):
		var holder := Node2D.new()
		var surface := FRMArtSurface.new()
		surface.source = source
		holder.add_child(surface)
		var actor := FRMArtActor.new()
		actor.binding = binding
		actor.foot_pivot = Vector2(16, 30)
		holder.add_child(actor)
		add_child(holder)
		await get_tree().process_frame
		check("real components installed " + str(cycle), surface.get("_texture") is Texture2D and actor.sprite_frames != null and actor.is_playing())
		holder.free()
		await get_tree().process_frame
		_sample("components_disposed", cycle)
	check("20 real component install/exit cycles leave no nodes", get_tree().get_node_count() == before)
	check("20 real component cycles leave no audio", _active_audio() == audio_before)
	check("shared atlas recipe never mutated", (binding.frames.get_frame_texture(&"walk", 0) as AtlasTexture).atlas == null)
	check("surface geometry refuses nonfinite input before drawing", not FRMArtSurface.input_error(source, Rect2(0, 0, INF, 1)).is_empty())
	check("actor geometry refuses wrong pivot before install", FRMArtActor.input_error(binding, 48.0, Vector2(999, 999)) == "foot_pivot_invalid")
	var space := FRMOpeningMapSpace.new()
	space.actor_art_fits[&"hanli"] = {"foot_pivot": Vector2(32, 60), "display_height": 48.0}
	space.actor_sources[&"hanli"] = source
	check("new fit derives the sole source dimension", space.actor_fit(&"hanli").source_size == Vector2(64, 64) and not space.actor_art_fits[&"hanli"].has("source_size"))
	space.actor_sources.clear()
	space.actor_art_fits[&"hanli"].source_size = Vector2(64, 64)
	check("v0 fit remains readable", space.actor_fit(&"hanli").source_size == Vector2(64, 64))
	space.actor_frames[&"hanli"] = binding
	check("frame canvas derives from frame authority", space.actor_fit(&"hanli").source_size == Vector2(32, 32))
	space.schema_version = 999
	check("unknown space version has no runtime fit", space.actor_fit(&"hanli").is_empty())
	await _verify_real_consumers(source, binding)
	await _verify_native_scene_slots()
	_verify_preflight_and_compatibility()
	_verify_embedded_sources(source)
	OS.set_environment("OPENING_ART_ROOT", prior_root)
	OS.set_environment("OPENING_ART_TRIAL", prior_enabled)
	print("TYPE_ART_BINDING_LIFECYCLE_METRICS " + JSON.stringify({"workload": "20 actual component pairs + 20 alternating home/town install/restore/exit", "sample_policy": "streamed; no retained sample array"}))
	print("TYPE_ART_BINDINGS_RESULT passed=%d failed=%d" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)

func _verify_real_consumers(source: FRMArtSource, walk: FRMArtFrames) -> void:
	SaveFileManager.test_save_file_path = "user://type-art-bindings-save.tres"
	var baseline := get_tree().get_node_count()
	var audio_baseline := _active_audio()
	_sample("world_baseline", -1)
	for cycle in range(20):
		var consumer := "home" if cycle % 2 == 0 else "town"
		DataManager.reset_file_data()
		DataManager.get_file_data().game_data = DataGame.new()
		var scene := load("res://scenes/levels/frm_opening_%s.tscn" % consumer) as PackedScene
		var world := scene.instantiate() as FRMWorldLevel
		world.map_space = world.map_space.duplicate(true) as FRMOpeningMapSpace
		var fit: Dictionary = world.map_space.actor_art_fits[&"hanli"]
		if consumer == "home":
			world.map_space.surface_sources[&"yard_surface"] = source
			world.map_space.actor_sources[&"hanli"] = source
			world.map_space.actor_frames[&"hanli_walk"] = walk
			fit.source_size = Vector2(64, 64)
			fit.alpha_bounds = Rect2(0, 0, 64, 64)
			fit.foot_pivot = Vector2(32, 60)
		else:
			var directions := FRMArtFrames.new()
			directions.source = source
			directions.frame_size = Vector2i(32, 32)
			directions.frames = SpriteFrames.new()
			directions.frames.remove_animation(&"default")
			for direction: StringName in [&"up", &"down", &"left", &"right"]:
				directions.frames.add_animation(direction)
				var atlas := AtlasTexture.new()
				atlas.region = Rect2(0, 0, 32, 32)
				directions.frames.add_frame(direction, atlas)
				directions.required_animations[direction] = 1
				directions.direction_animations[direction] = direction
			directions.default_animation = &"down"
			world.map_space.actor_frames[&"hanli"] = directions
			fit.source_size = Vector2(32, 32)
			fit.foot_pivot = Vector2(16, 30)
		world.map_space.actor_art_fits[&"hanli"] = fit
		get_tree().root.add_child(world)
		for frame in range(18): await get_tree().process_frame
		var player := Globals.get_player(1) as PlayerEntity
		check("real world player ready " + consumer, player != null and player.input_enabled)
		if player != null:
			var installed := player.get_node_or_null("OpeningAge10RearCandidate" if consumer == "home" else "OpeningTownHanLiStaticArt")
			check("real consumer installed changed resource " + consumer, installed != null)
			check("original sprite hidden only after successful install " + consumer, not (player.get_node("AnimatedSprite2D") as AnimatedSprite2D).visible)
			if consumer == "home": world._restore_player_trial_art()
			else: world._restore_town_hanli_art()
			for frame in range(2): await get_tree().process_frame
			check("restore shared sprite " + consumer, (player.get_node("AnimatedSprite2D") as AnimatedSprite2D).visible)
		world.queue_free()
		for frame in range(6): await get_tree().process_frame
		check("real world exited without retained nodes " + str(cycle), get_tree().get_node_count() == baseline)
		check("world/player signal owners released " + str(cycle), not is_instance_valid(world) and not is_instance_valid(player))
		check("real world left no active audio " + str(cycle), _active_audio() == audio_baseline)
		_sample("world_disposed", cycle)
	SaveFileManager.test_save_file_path = ""

func _verify_preflight_and_compatibility() -> void:
	# Package/source tests use explicit synthetic byte fixtures. Do not pretend
	# that private files are present merely because their descriptors are valid.
	var originals: Array[Dictionary] = []
	for name: String in ["home-yard", "home-idle", "home-walk", "town-idle"]:
		var input := load("res://resources/art_bindings/%s-source.tres" % name) as FRMArtSource
		originals.append({"input": input, "file_name": input.file_name, "sha256": input.sha256, "root_kind": input.root_kind})
		var fixture := Image.create(input.source_size.x, input.source_size.y, false, Image.FORMAT_RGBA8)
		fixture.fill(Color.CORNFLOWER_BLUE)
		input.file_name = "preflight-%s.png" % name
		input.root_kind = FRMArtSource.RootKind.OPENING
		var fixture_path := OS.get_environment("OPENING_ART_ROOT").path_join(input.file_name)
		check("write preflight byte fixture " + name, fixture.save_png(fixture_path) == OK)
		input.sha256 = FileAccess.get_sha256(fixture_path)
	var batch := load("res://content/production/type-engine/quality-bindings.tres") as ContentProductionBatch
	var report := ContentProductionPreflight.new().validate(batch)
	check("real art/world batch passes native preflight " + JSON.stringify(report.errors), report.ok)
	check("four source declarations checked against actual bytes without importing", report.asset_sources.size() == 4)
	var source_path := "res://resources/art_bindings/home-idle-source.tres"
	check("reverse graph exposes real source consumers", report.reverse_dependencies.has(source_path) and not report.reverse_dependencies[source_path].is_empty())
	var snapshot := ContentProductionCompatibility.snapshot(batch)
	check("snapshot includes observed verified byte identity", snapshot.ok and snapshot.asset_sources.size() == 4 and snapshot.asset_sources[source_path].observed.verified and snapshot.asset_sources[source_path].observed.sha256 == snapshot.asset_sources[source_path].sha256)
	var changed := snapshot.duplicate(true)
	changed.asset_sources[source_path].source_size = [128, 128]
	var comparison := ContentProductionCompatibility.compare(snapshot, changed)
	var revalidate := false
	for row: Dictionary in comparison.changes:
		if row.policy == "revalidate_art_bindings": revalidate = true
	check("geometry change requires revalidation while preserving Host ownership", comparison.ok and not comparison.compatible and revalidate)
	for field: String in ["sha256", "file_name", "scope", "schema_version"]:
		changed = snapshot.duplicate(true)
		changed.asset_sources[source_path][field] = "different-value" if field != "schema_version" else 999
		comparison = ContentProductionCompatibility.compare(snapshot, changed)
		revalidate = false
		for row: Dictionary in comparison.changes:
			if row.policy == "revalidate_art_bindings": revalidate = true
		check("same-size source identity changes require revalidation " + field, comparison.ok and not comparison.compatible and revalidate)
	changed.schema_version = 2
	check("unknown snapshot version refuses compatibility", not ContentProductionCompatibility.compare(snapshot, changed).ok)
	var original := load(source_path) as FRMArtSource
	var previous := original.schema_version
	original.schema_version = 999
	report = ContentProductionPreflight.new().validate(batch)
	var has_field := false
	for row: Dictionary in report.errors:
		if row.resource_path == source_path and row.field == "schema_version": has_field = true
	check("unknown source version gives actionable resource/field", not report.ok and has_field)
	original.schema_version = previous
	check("repair restores the same batch", ContentProductionPreflight.new().validate(batch).ok)
	var filename := original.file_name
	var digest := original.sha256
	var size := original.source_size
	for failure: String in ["file_name", "sha256", "source_size"]:
		if failure == "file_name": original.file_name = "absent-preflight-input.png"
		elif failure == "sha256": original.sha256 = "0".repeat(64)
		else: original.source_size += Vector2i(1, 0)
		report = ContentProductionPreflight.new().validate(batch)
		has_field = false
		for row: Dictionary in report.errors:
			if row.code == "art_source_bytes_invalid" and row.resource_path == source_path and row.field == failure: has_field = true
		check("preflight rejects actual byte failure with field " + failure, not report.ok and has_field)
		check("snapshot never blesses unverified bytes " + failure, not ContentProductionCompatibility.snapshot(batch).ok)
		original.file_name = filename
		original.sha256 = digest
		original.source_size = size
	check("byte repair restores the same batch", ContentProductionPreflight.new().validate(batch).ok)
	for saved: Dictionary in originals:
		saved.input.file_name = saved.file_name
		saved.input.sha256 = saved.sha256
		saved.input.root_kind = saved.root_kind

func _verify_embedded_sources(fixture: FRMArtSource) -> void:
	var space := load("res://content/production/type-engine/art-inline-sources.tres") as FRMOpeningMapSpace
	var alpha: FRMArtSource = space.surface_sources[&"alpha"]
	var beta: FRMArtSource = space.surface_sources[&"beta"]
	alpha.sha256 = fixture.sha256
	beta.sha256 = fixture.sha256
	var batch := ContentProductionBatch.new()
	batch.batch_id = "inline_art_fixture"
	batch.roots = [space.resource_path]
	var first := ContentProductionCompatibility.snapshot(batch)
	check("two saved embedded sources keep distinct snapshot keys", first.ok and first.asset_sources.size() == 2 and first.asset_sources.has(alpha.resource_path) and first.asset_sources.has(beta.resource_path))
	beta.source_id = alpha.source_id
	var duplicate := ContentProductionPreflight.new().validate(batch)
	var duplicate_rejected := false
	for row: Dictionary in duplicate.errors:
		if row.code == "duplicate_identity": duplicate_rejected = true
	check("same-owner embedded duplicate source ID rejects", not duplicate.ok and duplicate_rejected)
	beta.source_id = &"inline_beta"
	var replacement := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	replacement.fill(Color.TOMATO)
	alpha.file_name = "inline-replacement.png"
	var file := OS.get_environment("OPENING_ART_ROOT").path_join(alpha.file_name)
	check("write same-size embedded byte replacement", replacement.save_png(file) == OK)
	alpha.sha256 = FileAccess.get_sha256(file)
	var after := ContentProductionCompatibility.snapshot(batch)
	var compared := ContentProductionCompatibility.compare(first, after)
	var found := false
	for row: Dictionary in compared.changes:
		if row.id == alpha.resource_path and row.policy == "revalidate_art_bindings": found = true
	check("first embedded source replacement cannot disappear behind second", after.ok and compared.ok and not compared.compatible and found)
	for mode: String in ["added", "removed"]:
		var reduced := after.duplicate(true)
		reduced.asset_sources.erase(alpha.resource_path)
		compared = ContentProductionCompatibility.compare(reduced, after) if mode == "added" else ContentProductionCompatibility.compare(after, reduced)
		found = false
		for row: Dictionary in compared.changes:
			if row.kind == "asset_sources_" + mode and row.policy == "revalidate_art_bindings": found = true
		check("asset source set change requires revalidation " + mode, compared.ok and not compared.compatible and found)
	alpha.file_name = "fixture.png"
	alpha.sha256 = "0".repeat(64)
	beta.sha256 = "0".repeat(64)

func _verify_native_scene_slots() -> void:
	var enabled := OS.get_environment("OPENING_ART_TRIAL")
	OS.set_environment("OPENING_ART_TRIAL", "")
	SaveFileManager.test_save_file_path = "user://type-art-native-scenes.tres"
	for consumer: String in ["home", "town"]:
		DataManager.reset_file_data()
		DataManager.get_file_data().game_data = DataGame.new()
		var world := (load("res://scenes/levels/frm_opening_%s.tscn" % consumer) as PackedScene).instantiate() as FRMWorldLevel
		world.map_space = world.map_space.duplicate(true) as FRMOpeningMapSpace
		var layout := "courtyard" if consumer == "home" else "riverbank"
		world.map_space.presentation_scene = load("res://content/production/type-engine/presentation/%s.tscn" % layout) as PackedScene
		check("native Scene input has a valid contract " + consumer, world.map_space.validation_error().is_empty())
		get_tree().root.add_child(world)
		for frame in range(18): await get_tree().process_frame
		check("actual consumer mounts native Scene without private-art flag " + consumer, world.get_node_or_null("Layers/OpeningMapPresentation") != null)
		var player := Globals.get_player(1) as PlayerEntity
		check("native player remains available for Scene/Frames replacement " + consumer, player != null and (player.get_node("AnimatedSprite2D") as AnimatedSprite2D).visible)
		world.queue_free()
		for frame in range(6): await get_tree().process_frame
	SaveFileManager.test_save_file_path = ""
	OS.set_environment("OPENING_ART_TRIAL", enabled)
