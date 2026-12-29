extends Node
## Data-driven NPS route contract; does not execute Host outcomes or claim GUI acceptance.

class GenericJournalMap extends Node:
	var replay_event_ids: Array[String] = []

	func get_story_replay_event_ids() -> Array[String]:
		return replay_event_ids.duplicate()

const REGISTRY_PATH := "res://resources/performances/presentation-routes.tres"
const EXPECTED_ROUTES := [
	{"event": "frm_event_departure_from_home", "map": "frm_map_rural_village", "scene": "res://scenes/nps/frm_departure_from_home.tscn", "edition": true},
	{"event": "frm_event_qixuan_admission_trial", "map": "frm_map_caixia_intake_route", "scene": "res://scenes/nps/frm_qixuan_admission_trial.tscn", "edition": false},
	{"event": "frm_event_formula_assessment", "map": "frm_map_shenshou_valley", "scene": "res://scenes/nps/frm_formula_assessment.tscn", "edition": true},
	{"event": "frm_event_first_layer_recovery", "map": "frm_map_shenshou_valley", "scene": "res://scenes/nps/frm_first_layer_recovery.tscn", "edition": true},
	{"event": "frm_event_mysterious_bottle_sealed", "map": "frm_map_shenshou_valley", "scene": "res://scenes/nps/frm_mysterious_bottle_sealed.tscn", "edition": false},
	{"event": "frm_event_mysterious_bottle_green_liquid", "map": "frm_map_shenshou_valley", "scene": "res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn", "edition": false},
	{"event": "frm_event_li_stream_aid", "map": "u3_frm_map_caixia_gate_cliff", "scene": "res://scenes/nps/frm_li_stream_aid.tscn", "edition": false},
	{"event": "frm_event_mo_transfer_aftermath", "map": "u3_frm_map_mo_ritual_room", "scene": "res://scenes/nps/frm_mo_transfer_aftermath.tscn", "edition": false},
	{"event": "frm_event_li_chang_treatment", "map": "u3_frm_map_li_chang_courtyard", "scene": "res://scenes/nps/frm_li_chang_treatment.tscn", "edition": false},
	{"event": "frm_event_wind_art_training", "map": "frm_map_shenshou_valley", "scene": "res://scenes/nps/frm_wind_art_training.tscn", "edition": false},
	{"event": "frm_event_caixia_raid", "map": "u3_frm_map_caixia_gate_cliff", "scene": "res://scenes/nps/frm_caixia_raid.tscn", "edition": false},
	{"event": "frm_event_frm_return_home", "map": "frm_map_rural_village", "scene": "res://scenes/nps/frm_return_home.tscn", "edition": false}
]
const EXPECTED_JOURNAL_ENTRIES := [
	{"event_id": "frm_event_departure_from_home", "button_name": "ReplayDepartureButton", "title": "离开村庄", "source": "CH0001–CH0002 · 韩家村与青牛镇"},
	{"event_id": "frm_event_qixuan_admission_trial", "button_name": "ReplayAdmissionButton", "title": "七玄门入门考核", "source": "CH0003–CH0005 · 彩霞山入门试路"},
	{"event_id": "frm_event_formula_assessment", "button_name": "ReplayFormulaAssessmentButton", "title": "墨大夫考校", "source": "CH0008 · 两人的修习结果"},
	{"event_id": "frm_event_first_layer_recovery", "button_name": "ReplayFirstLayerRecoveryButton", "title": "初入第一层", "source": "CH0009 · 冲关与休养"},
	{"event_id": "frm_event_mysterious_bottle_sealed", "button_name": "ReplayBottleSealedButton", "title": "发现无名小瓶", "source": "CH0011–CH0012 · 小瓶仍然密封"},
	{"event_id": "frm_event_mysterious_bottle_green_liquid", "button_name": "ReplayBottleGreenLiquidButton", "title": "瓶中初见绿液", "source": "CH0013–CH0014 · 夜间白光与瓶中绿液"},
	{"event_id": "frm_event_li_stream_aid", "button_name": "ReplayLiStreamAidButton", "title": "溪边救治厉飞雨", "source": "CH0020–CH0021 · 溪边救治与固定结果"},
	{"event_id": "frm_event_mo_transfer_aftermath", "button_name": "ReplayMoTransferAftermathButton", "title": "墨大夫变故之后", "source": "CH0051–CH0057 · 变故后的固定事实"},
	{"event_id": "frm_event_li_chang_treatment", "button_name": "ReplayLiChangTreatmentButton", "title": "李长老救治", "source": "CH0070–CH0073 · 家属同意、余毒与固定疗效"},
	{"event_id": "frm_event_wind_art_training", "button_name": "ReplayWindArtTrainingButton", "title": "十八岁与术法训练", "source": "CH0074–CH0075 · 第八层与术法边界"},
	{"event_id": "frm_event_caixia_raid", "button_name": "ReplayCaixiaRaidButton", "title": "夜探七玄门", "source": "CH0076–CH0095 · 机关与固定结果战局"},
	{"event_id": "frm_event_frm_return_home", "button_name": "ReplayReturnHomeButton", "title": "离山与返乡", "source": "CH0096–CH0099 · 离别与历史性回顾"}
]

var passed := 0
var failed := 0

func _ready() -> void:
	call_deferred("_run")

func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("PRESENTATION_ROUTES_FAIL " + label)

func _run() -> void:
	var registry := load(REGISTRY_PATH) as NPSPresentationRouteRegistry
	_check("typed route registry loads", registry != null)
	if registry == null:
		_finish()
		return
	_check("all registered routes pass content preflight", registry.validation_error().is_empty())
	_check("exactly twelve currently approved story routes are registered", registry.routes.size() == EXPECTED_ROUTES.size())
	_check("journal metadata exactly preserves the twelve existing UI entries", registry.journal_entries() == EXPECTED_JOURNAL_ENTRIES)
	for expected: Dictionary in EXPECTED_ROUTES:
		var event_id := str(expected.event)
		var route := registry.get_route(event_id)
		_check("unique Host-approved route resolves: " + event_id, route != null)
		var resolution := registry.resolve(event_id, "")
		_check("default target resolves: " + event_id,
			bool(resolution.get("ok", false)) and resolution.get("map_id") == expected.map
			and resolution.get("scene_path") == expected.scene and resolution.get("scene") is PackedScene)
		_check("edition presence matches migration baseline: " + event_id,
			bool(resolution.get("has_edition_pair", false)) == bool(expected.edition))
		if bool(expected.edition):
			_check("both editions stay bound to approved event: " + event_id,
				resolution.get("technical") is NPSPerformanceDefinition
				and resolution.get("replacement") is NPSPerformanceDefinition
				and resolution.technical.event_id == event_id and resolution.replacement.event_id == event_id)

	var departure := registry.resolve("frm_event_departure_from_home", "res://scenes/levels/frm_opening_home.tscn")
	_check("opening-home world selects its authored family variant",
		bool(departure.get("ok", false)) and departure.scene_path == "res://scenes/nps/frm_opening_family.tscn"
		and departure.technical.edition_id == "opening-family-technical-v1"
		and departure.replacement.edition_id == "opening-family-replacement-v1")
	var other_world := registry.resolve("frm_event_departure_from_home", "res://scenes/levels/frm_han_village.tscn")
	_check("legacy village keeps the original departure route",
		bool(other_world.get("ok", false)) and other_world.scene_path == "res://scenes/nps/frm_departure_from_home.tscn"
		and other_world.technical.edition_id == "departure-technical-v1")

	var bridge: Node = load("res://scripts/nps/frm_campaign_host_bridge.gd").new()
	var home_world := (load("res://scenes/levels/frm_opening_home.tscn") as PackedScene).instantiate()
	bridge.world = home_world
	var prior_edition := OS.get_environment("GV001_EDITION")
	OS.set_environment("GV001_EDITION", "")
	var selected_scenes: Array[PackedScene] = bridge.call("_event_scenes", "frm_event_departure_from_home")
	var selected_definition := bridge.call("_performance_definition", "frm_event_departure_from_home", selected_scenes) as NPSPerformanceDefinition
	_check("bridge compatibility wrapper consumes registered world variant",
		selected_scenes.size() == 1 and selected_scenes[0].resource_path == "res://scenes/nps/frm_opening_family.tscn"
		and selected_definition != null and selected_definition.edition_id == "opening-family-technical-v1")
	OS.set_environment("GV001_EDITION", "replacement")
	selected_definition = bridge.call("_performance_definition", "frm_event_departure_from_home", selected_scenes) as NPSPerformanceDefinition
	_check("debug replacement selection follows registered pair",
		selected_definition != null and selected_definition.edition_id == "opening-family-replacement-v1")
	OS.set_environment("GV001_EDITION", prior_edition)
	_check("map guard rejects cross-map and unknown events",
		not bridge.call("_event_map_matches", "frm_event_departure_from_home", "frm_map_shenshou_valley")
		and not bridge.call("_event_map_matches", "unregistered_event", "frm_map_rural_village"))
	bridge.free()
	home_world.free()

	_check("unknown event fails closed", registry.resolve("unregistered_event", "").error == "route_unregistered")
	var duplicate_registry := _copy_registry(registry)
	duplicate_registry.routes.append(registry.routes[0])
	_check("duplicate event fails closed", duplicate_registry.resolve("frm_event_departure_from_home", "").error == "route_duplicate_event"
		and duplicate_registry.get_route("frm_event_departure_from_home") == null)
	var duplicate_journal_ids: Array[String] = []
	for entry: Dictionary in duplicate_registry.journal_entries():
		duplicate_journal_ids.append(str(entry.event_id))
	_check("duplicate route IDs are excluded from the journal entirely",
		duplicate_journal_ids.size() == EXPECTED_JOURNAL_ENTRIES.size() - 1
		and "frm_event_departure_from_home" not in duplicate_journal_ids)
	var broken_journal_registry := _registry_with_route(registry, "frm_event_formula_assessment")
	broken_journal_registry.get_route("frm_event_formula_assessment").default_scene_path = "res://scenes/nps/missing-journal-route.tscn"
	var broken_journal_ids: Array[String] = []
	for entry: Dictionary in broken_journal_registry.journal_entries():
		broken_journal_ids.append(str(entry.event_id))
	_check("invalid route assets are omitted without hiding unrelated journal entries",
		broken_journal_ids.size() == EXPECTED_JOURNAL_ENTRIES.size() - 1
		and "frm_event_formula_assessment" not in broken_journal_ids
		and "frm_event_mysterious_bottle_sealed" in broken_journal_ids)
	var invalid_route_registry := _registry_with_route(registry, "frm_event_formula_assessment")
	var invalid_route := invalid_route_registry.get_route("frm_event_formula_assessment")
	invalid_route.default_scene_path = "res://scenes/nps/../../outside.tscn"
	_check("illegal route path is rejected", invalid_route_registry.resolve("frm_event_formula_assessment", "").error == "route_default_scene_path_invalid")
	var missing_edition_registry := _registry_with_route(registry, "frm_event_formula_assessment")
	var missing_edition_route := missing_edition_registry.get_route("frm_event_formula_assessment")
	missing_edition_route.technical_edition_path = "res://resources/performances/missing-technical.tres"
	_check("invalid registered edition fails closed without scene fallback",
		missing_edition_registry.resolve("frm_event_formula_assessment", "").error == "route_edition_missing")
	var duplicate_edition_registry := _registry_with_route(registry, "frm_event_formula_assessment")
	var duplicate_edition_route := duplicate_edition_registry.get_route("frm_event_formula_assessment")
	duplicate_edition_route.replacement_edition_path = duplicate_edition_route.technical_edition_path
	_check("technical and replacement slots cannot point at the same edition", duplicate_edition_registry.resolve("frm_event_formula_assessment", "").error == "route_edition_pair_duplicate")
	var missing_world_variant_registry := _registry_with_route(registry, "frm_event_departure_from_home")
	var missing_world_variant := missing_world_variant_registry.get_route("frm_event_departure_from_home").world_scene_variants[0]
	missing_world_variant.world_scene_path = "res://scenes/levels/missing-opening-world.tscn"
	_check("selected missing world variant fails locally and default route remains usable",
		missing_world_variant_registry.resolve("frm_event_departure_from_home", "res://scenes/levels/missing-opening-world.tscn").error == "route_world_scene_missing"
		and missing_world_variant_registry.resolve("frm_event_departure_from_home", "").ok)
	var locally_broken_registry := _registry_with_route(registry, "frm_event_formula_assessment")
	var locally_broken_route := locally_broken_registry.get_route("frm_event_formula_assessment")
	locally_broken_route.default_scene_path = "res://scenes/nps/missing-route-scene.tscn"
	_check("one broken route does not disable an unrelated route",
		not locally_broken_registry.resolve("frm_event_formula_assessment", "").ok
		and locally_broken_registry.resolve("frm_event_mysterious_bottle_sealed", "").ok)
	var authoring_route := NPSPresentationRoute.new()
	authoring_route.event_id = "frm_event_departure_from_home"
	authoring_route.map_id = "frm_map_rural_village"
	authoring_route.default_scene_path = "res://content/production/departure-candidate/stage.tscn"
	authoring_route.technical_edition_path = "res://content/production/departure-candidate/technical.tres"
	authoring_route.replacement_edition_path = "res://content/production/departure-candidate/replacement.tres"
	var authoring_variant := NPSPresentationRouteWorldScene.new()
	authoring_variant.world_scene_path = "res://content/production/departure-candidate/world.tscn"
	authoring_variant.scene_path = "res://content/production/departure-candidate/alternate-stage.tscn"
	authoring_variant.technical_edition_path = authoring_route.technical_edition_path
	authoring_variant.replacement_edition_path = authoring_route.replacement_edition_path
	authoring_route.world_scene_variants = [authoring_variant]
	_check("content production output paths can be registered without moving files", authoring_route.validation_error().is_empty())
	authoring_route.default_scene_path = "res://user://outside.tscn"
	_check("route rejects paths outside project content roots", authoring_route.validation_error() == "route_default_scene_path_invalid")
	var unapproved_registry := _copy_registry(registry)
	var unapproved_route := registry.routes[0].duplicate(true) as NPSPresentationRoute
	unapproved_route.event_id = "frm_event_unapproved_route"
	unapproved_registry.routes = [unapproved_route]
	_check("presentation data cannot approve its own Host event",
		unapproved_registry.resolve("frm_event_unapproved_route", "").error == "event_not_host_approved")
	await _check_first_layer_bound_editions(registry)
	await _check_journal_ui_filter()
	_finish()

func _check_journal_ui_filter() -> void:
	var ui_scene := load("res://scenes/ui/player_rpg_ui.tscn") as PackedScene
	_check("shared RPG journal UI scene is available for route-backed map filtering", ui_scene != null)
	if ui_scene == null:
		return
	var map := GenericJournalMap.new()
	map.replay_event_ids = ["frm_event_first_layer_recovery"]
	get_tree().root.add_child(map)
	var ui := ui_scene.instantiate() as CanvasLayer
	map.add_child(ui)
	await get_tree().process_frame
	var buttons: Dictionary = ui.get("_story_replay_buttons")
	_check("generic content map sees only replay IDs declared by its profile",
		buttons.size() == 1 and buttons.has("frm_event_first_layer_recovery")
		and ui.find_child("ReplayFirstLayerRecoveryButton", true, false) is Button)
	map.queue_free()
	await get_tree().process_frame
	var unfiltered_world := Node.new()
	get_tree().root.add_child(unfiltered_world)
	var unfiltered_ui := ui_scene.instantiate() as CanvasLayer
	unfiltered_world.add_child(unfiltered_ui)
	await get_tree().process_frame
	var unfiltered_buttons: Dictionary = unfiltered_ui.get("_story_replay_buttons")
	_check("legacy maps without a replay filter retain the full approved journal",
		unfiltered_buttons.size() == EXPECTED_JOURNAL_ENTRIES.size())
	unfiltered_world.queue_free()
	await get_tree().process_frame

func _check_first_layer_bound_editions(registry: NPSPresentationRouteRegistry) -> void:
	var prior_save_path := SaveFileManager.test_save_file_path
	var conductor := NPSConductor.new()
	add_child(conductor)
	await get_tree().process_frame
	for edition_key in ["technical", "replacement"]:
		SaveFileManager.test_save_file_path = "user://gv001-presentation-routes-first-layer-%s.tres" % edition_key
		DataManager.reset_file_data()
		var owner: SaveFileManager = DataManager.get_file_data()
		owner.game_data = DataGame.new()
		owner.game_data.level = "res://scenes/levels/frm_shenshou_valley.tscn"
		owner.player_data[1] = DataPlayer.new()
		_check("O07 %s test owner initializes in isolated save" % edition_key, owner.write_save_file() == OK)
		var resolution := registry.resolve("frm_event_first_layer_recovery", "res://scenes/levels/frm_shenshou_valley.tscn")
		var definition := resolution.get(edition_key) as NPSPerformanceDefinition
		conductor.set_presentation_context({"map_id": "frm_map_shenshou_valley"})
		var started := bool(resolution.get("ok", false)) and conductor.begin_bound_catalog_presentation(definition)
		await get_tree().process_frame
		var score := conductor.current.get("score") as NPSStageScore if conductor.current != null else null
		var configured_media := definition.media[0] as NPSStageMedia if definition != null and not definition.media.is_empty() else null
		var active_media := conductor.current.get("_stage_media") as NPSStageMedia if conductor.current != null else null
		var edition_caption := conductor.current.get_node_or_null("TechnicalEdition") as Label if conductor.current != null else null
		_check("O07 %s edition starts through the registered Host route" % edition_key,
			started and conductor.active and conductor.current != null
			and conductor.current.scene_file_path == "res://scenes/nps/frm_first_layer_recovery.tscn"
			and score != null and score.event_id == "frm_event_first_layer_recovery"
			and score.validation_error().is_empty())
		_check("O07 %s edition media reaches the live Stage and caption" % edition_key,
			started and configured_media != null and active_media != null and edition_caption != null
			and edition_caption.visible and edition_caption.text == configured_media.edition_caption
			and active_media.texture != null and active_media.texture.resource_path == configured_media.texture.resource_path)
		if conductor.active:
			conductor.abort_all()
			await get_tree().process_frame
		_check("O07 %s abort returns control without a committed outcome" % edition_key,
			not conductor.active and not get_tree().paused
			and NPSOutcomeLedger.new(owner).committed_event_count("frm_event_first_layer_recovery") == 0)
		DataManager.reset_file_data()
	conductor.queue_free()
	await get_tree().process_frame
	SaveFileManager.test_save_file_path = prior_save_path

func _copy_registry(source: NPSPresentationRouteRegistry) -> NPSPresentationRouteRegistry:
	return source.duplicate(true) as NPSPresentationRouteRegistry

func _registry_with_route(source: NPSPresentationRouteRegistry, event_id: String) -> NPSPresentationRouteRegistry:
	var copy := _copy_registry(source)
	for index in range(copy.routes.size()):
		if copy.routes[index].event_id == event_id:
			copy.routes[index] = copy.routes[index].duplicate(true) as NPSPresentationRoute
			return copy
	return copy

func _finish() -> void:
	print("PRESENTATION_ROUTES_RESULT passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 2)
