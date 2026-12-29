extends Node
## Focused map navigation, collision, Host-seam, and return regression.

const EXPLORATION_SCENE := preload("res://scenes/levels/frm_exploration_map.tscn")
const ASYNC_FAILURE_TRANSFER_SCRIPT := preload("res://tests/frm/world/frm_async_failure_transfer.gd")
const WORLD_ROUTE_PROGRESS := preload("res://scripts/frm/reuse/frm_world_route_progress.gd")
const WORLD_HUD_COORDINATOR := preload("res://scripts/frm/reuse/frm_world_hud_coordinator.gd")
const OPENING_FAMILY_PROGRESS := preload("res://scripts/frm/reuse/frm_opening_family_progress.gd")
const PEAK_BOTTLE_PROGRESS := preload("res://scripts/frm/reuse/frm_peak_bottle_progress.gd")
const LOW_FPS_DIAGNOSTIC_THRESHOLD := 30.0
const SCRIPT_TIME_DIAGNOSTIC_THRESHOLD_MS := 50.0
const MEMORY_GROWTH_DIAGNOSTIC_THRESHOLD_BYTES := 1024 * 1024
const OBJECT_GROWTH_DIAGNOSTIC_THRESHOLD := 128
const NODE_GROWTH_DIAGNOSTIC_THRESHOLD := 64
const RESOURCE_GROWTH_DIAGNOSTIC_THRESHOLD := 64
const SLOW_SCENE_TRANSITION_THRESHOLD_MS := 1000
const MAP_SCENES := [
	"res://scenes/levels/frm_han_village.tscn",
	"res://scenes/levels/frm_qingniu_town.tscn",
	"res://scenes/levels/frm_caixia_intake_route.tscn",
	"res://scenes/levels/frm_shenshou_valley.tscn",
	"res://scenes/levels/frm_red_water_peak.tscn",
	"res://scenes/levels/frm_caixia_gate_cliff.tscn",
	"res://scenes/levels/frm_hidden_pool.tscn",
	"res://scenes/levels/frm_hidden_ravine.tscn",
	"res://scenes/levels/frm_mo_ritual_room.tscn",
	"res://scenes/levels/frm_li_chang_courtyard.tscn"
]
const FROZEN_MAP_IDS_BY_SCENE := {
	"res://scenes/levels/frm_han_village.tscn": "frm_map_rural_village",
	"res://scenes/levels/frm_qingniu_town.tscn": "frm_map_qingniu_town",
	"res://scenes/levels/frm_caixia_intake_route.tscn": "frm_map_caixia_intake_route",
	"res://scenes/levels/frm_shenshou_valley.tscn": "frm_map_shenshou_valley",
	"res://scenes/levels/frm_red_water_peak.tscn": "frm_map_red_water_peak",
	"res://scenes/levels/frm_caixia_gate_cliff.tscn": "u3_frm_map_caixia_gate_cliff",
	"res://scenes/levels/frm_hidden_pool.tscn": "u3_frm_map_hidden_pool",
	"res://scenes/levels/frm_hidden_ravine.tscn": "u3_frm_map_hidden_ravine",
	"res://scenes/levels/frm_mo_ritual_room.tscn": "u3_frm_map_mo_ritual_room",
	"res://scenes/levels/frm_li_chang_courtyard.tscn": "u3_frm_map_li_chang_courtyard"
}
## Explicit scene variants that reuse an existing geographic map identity for
## opening chapter presentation. Every other frm_world_base scene is a canonical
## map and must appear in MAP_SCENES/FROZEN_MAP_IDS_BY_SCENE.
const OPENING_MAP_VARIANTS := {
	"res://scenes/levels/frm_opening_training_level.tscn": {
		"canonical_scene": "res://scenes/levels/frm_shenshou_valley.tscn",
		"map_id": "frm_map_shenshou_valley",
		"source_chapters": "BOOK-FRM CH0005–CH0009 · 神手谷开篇修习"
	},
	"res://scenes/levels/frm_opening_bottle_route.tscn": {
		"canonical_scene": "res://scenes/levels/frm_red_water_peak.tscn",
		"map_id": "frm_map_red_water_peak",
		"source_chapters": "BOOK-FRM CH0009–CH0010 · 赤水峰山路与拾瓶"
	},
	"res://scenes/levels/frm_opening_bottle_return_room.tscn": {
		"canonical_scene": "res://scenes/levels/frm_shenshou_valley.tscn",
		"map_id": "frm_map_shenshou_valley",
		"source_chapters": "BOOK-FRM CH0010 · 回到住处"
	}
}
## Explicit non-canonical production template. Generated content/production
## instances are kept outside scenes/levels; this single template is not a
## geographic identity and must never enter the canonical route inventory.
const CONTENT_MAP_TEMPLATES := {
	"res://scenes/levels/frm_content_map.tscn": {
		"map_id": "frm_map_content_fixture_a",
		"source_scope": "INTERNAL CONTENT FIXTURE · NOT CANON",
		"consumer_script": "res://scripts/frm/frm_content_map.gd",
	}
}
## Frozen CH0001–CH0099 inter-scene routes. Exact route IDs, scene paths and
## arrival markers are checked against each live map below.
const PLAYER_ROUTE_INVENTORY := [
	{"source": "frm_map_rural_village", "route_id": "leave_village", "scene": "res://scenes/levels/frm_qingniu_town.tscn", "arrival": "QingniuFromVillage"},
	{"source": "frm_map_qingniu_town", "route_id": "u4_return_to_village", "scene": "res://scenes/levels/frm_han_village.tscn", "arrival": "VillageFromTown"},
	{"source": "frm_map_qingniu_town", "route_id": "escort_to_trial", "scene": "res://scenes/levels/frm_caixia_intake_route.tscn", "arrival": "CaixiaFromTown"},
	{"source": "frm_map_caixia_intake_route", "route_id": "move_to_shenshou_valley", "scene": "res://scenes/levels/frm_shenshou_valley.tscn", "arrival": "ValleyFromTrial"},
	{"source": "frm_map_shenshou_valley", "route_id": "visit_red_water_peak", "scene": "res://scenes/levels/frm_red_water_peak.tscn", "arrival": "PeakFromValley"},
	{"source": "frm_map_red_water_peak", "route_id": "return_to_shenshou_valley", "scene": "res://scenes/levels/frm_shenshou_valley.tscn", "arrival": "ValleyFromPeak"},
	{"source": "frm_map_shenshou_valley", "route_id": "four_year_return", "scene": "res://scenes/levels/frm_caixia_gate_cliff.tscn", "arrival": "GateCliffFromValley"},
	{"source": "u3_frm_map_caixia_gate_cliff", "route_id": "leave_gate_cliff", "scene": "res://scenes/levels/frm_shenshou_valley.tscn", "arrival": "ValleyFromGateCliff"},
	{"source": "frm_map_shenshou_valley", "route_id": "hidden_pool", "scene": "res://scenes/levels/frm_hidden_pool.tscn", "arrival": "PoolFromValley"},
	{"source": "u3_frm_map_hidden_pool", "route_id": "pool_to_valley", "scene": "res://scenes/levels/frm_shenshou_valley.tscn", "arrival": "ValleyFromPool"},
	{"source": "u3_frm_map_hidden_pool", "route_id": "enter_hidden_ravine", "scene": "res://scenes/levels/frm_hidden_ravine.tscn", "arrival": "RavineFromPool"},
	{"source": "u3_frm_map_hidden_ravine", "route_id": "return_to_mo", "scene": "res://scenes/levels/frm_mo_ritual_room.tscn", "arrival": "RitualFromRavine"},
	{"source": "u3_frm_map_mo_ritual_room", "route_id": "return_after_six_months", "scene": "res://scenes/levels/frm_shenshou_valley.tscn", "arrival": "ValleyAfterMo"},
	{"source": "frm_map_shenshou_valley", "route_id": "answer_poisoned_elder_bell", "scene": "res://scenes/levels/frm_li_chang_courtyard.tscn", "arrival": "CourtyardFromValley"},
	{"source": "u3_frm_map_li_chang_courtyard", "route_id": "leave_courtyard_after_treatment", "scene": "res://scenes/levels/frm_shenshou_valley.tscn", "arrival": "ValleyFromTreatment"},
	{"source": "frm_map_shenshou_valley", "route_id": "caixia_night_scout", "scene": "res://scenes/levels/frm_caixia_gate_cliff.tscn", "arrival": "GateCliffFromTraining"},
	{"source": "u3_frm_map_caixia_gate_cliff", "route_id": "leave_seven_xuan", "scene": "res://scenes/levels/frm_han_village.tscn", "arrival": "VillageFromSevenXuan"}
]

var passed := 0
var failed: Array[String] = []
var _transfer_start_events := 0
var _transfer_complete_events := 0
var _scene_load_failure_events: Array[Dictionary] = []
var _soak_seconds := 0
var _scene_transition_started_msec := -1
var _scene_transition_from_map := "unknown"
var _scene_transition_durations_msec: Array[int] = []
var _cold_route_probe_enabled := false
var _cold_route_probe_armed := false
var _cold_route_probe_complete := false
var _cold_route_probe_request_started_usec := -1
var _cold_route_probe_load_started_usec := -1
var _cold_route_probe_midpoint_usec := -1
var _cold_route_probe_cache_before_request := false
var _cold_route_probe_cache_at_load_start := false
var _runtime_samples: Array[Dictionary] = []
var _runtime_frame_process_ms: Array[float] = []
var _runtime_diagnostic_count := 0
var _runtime_started_msec := 0
var _runtime_window_ended_msec := 0
var _next_runtime_sample_msec := 0
var _last_slow_frame_diagnostic_msec := -1000
var _collect_runtime_metrics := false
var _runtime_window_active := false
## Test-only Host adapter: durable map facts survive scene replacement here.
var host_facts: Dictionary = {}
var _route_test_event_gate_result := true
var _route_test_story_committed_result := false
var _route_test_event_gate_arguments: Array[String] = []
var _route_test_story_arguments: Array[String] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("soak_seconds="):
			_soak_seconds = maxi(0, argument.trim_prefix("soak_seconds=").to_int())
		elif argument == "cold_route_probe":
			_cold_route_probe_enabled = true
	_runtime_started_msec = Time.get_ticks_msec()
	_collect_runtime_metrics = _soak_seconds > 0 and not OS.get_cmdline_args().has("--headless")
	if _collect_runtime_metrics:
		SceneManager.load_start.connect(Callable(self, "_record_scene_transition_start"))
		SceneManager.load_complete.connect(Callable(self, "_record_scene_transition_complete"))
	call_deferred("_run")

func _process(_delta: float) -> void:
	if not _collect_runtime_metrics or not _runtime_window_active:
		return
	var sample_msec := Time.get_ticks_msec()
	_record_runtime_frame_metrics(
		float(Performance.get_monitor(Performance.TIME_FPS)),
		float(Performance.get_monitor(Performance.TIME_PROCESS)),
		sample_msec
	)
	if sample_msec >= _next_runtime_sample_msec:
		_sample_runtime_metrics()
		_next_runtime_sample_msec = sample_msec + 1000

func _run() -> void:
	_assert_runtime_metrics_window_contract()
	_assert_route_progress_component_contract()
	_assert_world_hud_coordinator_contract()
	_assert_opening_family_progress_contract()
	_assert_peak_bottle_progress_contract()
	SaveFileManager.test_save_file_path = "user://frm-exploration-test.tres"
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()
	if _cold_route_probe_enabled:
		await _run_cold_route_probe()
		_finish()
		return
	_assert_frozen_inventory_covers_authored_maps()
	_assert_authored_chapter_scope()

	var level: FRMWorldLevel
	for scene_path: String in MAP_SCENES:
		level = await _load_level(scene_path)
		if level == null:
			_finish()
			return
		_assert_frozen_route_inventory(level, scene_path)
		if level.map_id == "frm_map_shenshou_valley":
			await _check_training_hud_layout(level)
		var world_landmarks: Array[Dictionary] = level._landmark_data()
		level.map_art.set_landmarks(world_landmarks)
		var expected_landmark_ids: Array[String] = []
		for target: Dictionary in level.targets:
			var target_id := str(target.get("id", ""))
			if target_id.begins_with("ga_discovery_") or not level._opening_target_is_ready(target_id):
				continue
			if target_id == "g08_optional_practice" and not level._g08_optional_practice_is_unlocked():
				continue
			if not level._target_is_ready(target_id):
				continue
			expected_landmark_ids.append(target_id)
		var landmark_ids_reach_map_art := world_landmarks.size() == expected_landmark_ids.size()
		var selected_world_label_is_renderable := false
		if not expected_landmark_ids.is_empty():
			level.map_art.set_navigation_target(expected_landmark_ids[0])
		for index in range(mini(world_landmarks.size(), expected_landmark_ids.size())):
			var landmark: Dictionary = level.map_art.landmarks[index]
			landmark_ids_reach_map_art = landmark_ids_reach_map_art \
				and str(world_landmarks[index].get("id", "")) == expected_landmark_ids[index] \
				and str(landmark.get("id", "")) == expected_landmark_ids[index]
			if str(landmark.get("id", "")) == level.map_art.navigation_target_id:
				selected_world_label_is_renderable = level.map_art._should_draw_landmark_label(landmark)
		check("world landmark IDs reach map-art navigation label selection on " + level.map_id,
			landmark_ids_reach_map_art and selected_world_label_is_renderable)
		if level.map_id == "frm_map_caixia_intake_route":
			var qixuan_step_ids := ["gate_briefing", "bamboo_slope", "rock_face", "rope_climb", "noon_cutoff"]
			var qixuan_ids_reach_map_art := true
			for index in range(qixuan_step_ids.size()):
				var step_id: String = qixuan_step_ids[index]
				var found_numbered_landmark := false
				for landmark: Dictionary in level.map_art.landmarks:
					if str(landmark.get("id", "")) == step_id:
						found_numbered_landmark = level.map_art._qixuan_trial_marker_number(step_id) == index + 1
						break
				qixuan_ids_reach_map_art = qixuan_ids_reach_map_art and found_numbered_landmark
			check("world landmark IDs reach Qixuan numbered waymarks through map art", qixuan_ids_reach_map_art)
		var exploration := await _mount_component(level)
		if exploration == null:
			check("component mounts on " + level.map_id, false)
			continue
		await _assert_map_guidance_localization(level, exploration)
		var marker_positions: Array[Vector2] = []
		for target: Dictionary in level.targets:
			marker_positions.append(target["position"])
		var audit: Dictionary = exploration.navigation_audit(marker_positions)
		print("FRM_EXPLORATION_AUDIT ", level.map_id, " ", audit)
		check("art, navigation and collision share the playable world bounds on " + level.map_id, _check_world_bounds_alignment(level))
		if level.map_id == "frm_map_shenshou_valley":
			check("real player collision holds at all four world edges", _check_player_world_edges(level))
		check("two connected route choices on " + level.map_id, bool(audit.routes_connected) and float(audit.route_length_delta) > 80.0)
		check("route choices are physically separated and in bounds on " + level.map_id, bool(audit.route_points_in_bounds) and float(audit.route_divergence) >= 40.0)
		var route_cues_valid := bool(audit.route_labels_complete) and bool(audit.route_labels_in_bounds)
		route_cues_valid = route_cues_valid and _route_labels_are_distinct(exploration.get_route_labels())
		route_cues_valid = route_cues_valid and _route_labels_track_their_routes(exploration)
		check("scoped route labels are complete and visible on " + level.map_id, route_cues_valid)
		check("route labels leave Host interactions and local finds readable on " + level.map_id,
			_route_labels_leave_interactions_clear(level, exploration))
		check("matching collision leaves routes and approaches clear on " + level.map_id, bool(audit.routes_clear) and bool(audit.all_approaches_clear))
		check("the player can traverse every authored route segment on " + level.map_id, _check_route_traversal(exploration))
		var character_targets := _character_targets(level)
		if not character_targets.is_empty():
			check("live NPC collision footprint leaves both traversal routes open on " + level.map_id, await _check_npc_route_clearance(level, exploration, character_targets))
		if level.map_id == "frm_map_shenshou_valley":
			check("optional practice opponents spawn outside the authored traversal routes", await _check_practice_spawn_clearance(level, exploration))
		check("every Host target and discoverable is reachable on " + level.map_id, bool(audit.targets_reachable) and int(audit.unreachable_count) == 0)
		check("survey and Host interaction prompts remain distinct on " + level.map_id, int(audit.overlapping_discoveries) == 0)
		check("local obstacle collision matches visible bounds on " + level.map_id, await _check_obstacles(exploration))
		check("map contributes two stable local discovery IDs on " + level.map_id, exploration.get_discovery_ids().size() == 2)
		check("map shows at least one readable caution cue on " + level.map_id, not exploration.get_hazard_cues().is_empty())
		if level.map_id == "frm_map_caixia_intake_route":
			var trial_steps := ["gate_briefing", "bamboo_slope", "rock_face", "rope_climb", "noon_cutoff"]
			var trial_markers_ordered := true
			for index in range(trial_steps.size()):
				trial_markers_ordered = trial_markers_ordered and level.map_art._qixuan_trial_marker_number(trial_steps[index]) == index + 1
			check("Qixuan trial landmarks show numbered waymarks in checkpoint order", trial_markers_ordered)
			check("post-trial valley exit keeps its distinct unnumbered route marker",
				level.map_art._qixuan_trial_marker_number("move_to_shenshou_valley") == 0)
		if level.map_id == "frm_map_shenshou_valley":
			var unreachable_audit: Dictionary = exploration.navigation_audit([Vector2(2400, 1800)])
			check("navigation audit rejects a far off-map target", not bool(unreachable_audit.targets_reachable) and int(unreachable_audit.unreachable_count) == 1)
			var valley_player: PlayerEntity = Globals.get_player(1)
			var saved_position := valley_player.global_position
			var saved_flags: Dictionary = level.campaign.flags.duplicate(true)
			level.campaign.flags["frm_zhang_tie_meal"] = true
			level.campaign.flags["frm_mo_medicine_instruction"] = true
			level.campaign.flags["frm_gathered_herbs"] = false
			level.campaign.flags["frm_medicine_studied"] = false
			valley_player.global_position = level.to_global(Vector2(650.37, 411.42))
			check("active herb objective remains the nearest ready E target and HUD prompt",
				level._objective_target_id() == "herbs"
				and str(level._nearest_target(true).get("id", "")) == "herbs"
				and str(level._nearest_target().get("id", "")) == "herbs"
				and str(level.get_frm_ui_context().get("prompt", "")).contains("草药"))
			valley_player.global_position = saved_position
			level.campaign.flags = saved_flags
			var sparring_flags := level.campaign.flags.duplicate(true)
			var practice_target: Dictionary = level._target_by_id("g08_optional_practice")
			var objective_map := level.exploration_map as FRMExplorationMap
			valley_player.global_position = level.to_global(Vector2(801.246, 365.020))
			level.campaign.flags["frm_basic_dummy_practice"] = false
			if objective_map != null:
				objective_map._refresh_host_landmarks()
			var optional_hidden_before_unlock := true
			for landmark: Dictionary in level.map_art.landmarks:
				optional_hidden_before_unlock = optional_hidden_before_unlock \
					and str(landmark.get("id", "")) != "g08_optional_practice"
			level.campaign.flags["frm_basic_dummy_practice"] = true
			var mainline_target_id := level._objective_target_id()
			var mainline_copy := level._objective_copy()
			if objective_map != null:
				objective_map._refresh_host_landmarks()
				objective_map._update_navigation_hint()
			var practice_landmark: Dictionary
			for landmark: Dictionary in level.map_art.landmarks:
				if str(landmark.get("id", "")) == "g08_optional_practice":
					practice_landmark = landmark
			var camera := level.get_node_or_null("GameCamera2D") as Camera2D
			var viewport_640x400 := Vector2(640.0, 400.0)
			var zoom := camera.zoom if camera != null else Vector2.ONE
			var bounds := FRMWorldGeometry.PLAYABLE_BOUNDS
			var camera_center := Vector2(
				clampf(valley_player.global_position.x, bounds.position.x + viewport_640x400.x / (2.0 * zoom.x), bounds.end.x - viewport_640x400.x / (2.0 * zoom.x)),
				clampf(valley_player.global_position.y, bounds.position.y + viewport_640x400.y / (2.0 * zoom.y), bounds.end.y - viewport_640x400.y / (2.0 * zoom.y)))
			var practice_screen_position := viewport_640x400 * 0.5 \
				+ (level.to_global(practice_target.position) - camera_center) * zoom
			level._refresh_hud()
			check("the optional sparring marker appears after CH0006 and stays above the 640x400 bottom HUD",
				optional_hidden_before_unlock and not practice_landmark.is_empty()
				and practice_landmark.get("label", "") == "可选对练"
				and practice_screen_position.y >= 140.0 and practice_screen_position.y <= 288.0
				and level.map_art._landmark_label_layout(practice_landmark, true).size() > 0)
			check("post-Continue E reaches optional sparring while the mainline objective and navigator remain visible",
				mainline_target_id == level._objective_target_id()
				and mainline_copy == level._objective_copy()
				and str(level._nearest_target(true).get("id", "")) == "g08_optional_practice"
				and str(level.get_frm_ui_context().get("prompt", "")).contains("可选对练")
				and objective_map != null and objective_map._navigation_target_id == mainline_target_id
				and level.map_art.navigation_target_id == mainline_target_id)
			valley_player.global_position = saved_position
			level.campaign.flags = sparring_flags
			var sparring_chapter_id := level.campaign.chapter_id
			level.campaign.set_chapter("u3_frm_gc_valley_physician")
			for flag_id: String in [
				"frm_basic_dummy_practice",
				"frm_last_two_layers_found",
				"frm_other_intro_spells_unlearned",
				"frm_medical_duties_taken",
				"frm_private_valley_granted",
				"frm_maid_offer_refused",
				"frm_valley_bell_rule_set"
			]:
				level.campaign.set_flag(flag_id)
			level.campaign.set_flag("frm_poisoned_elder_call_received", false)
			valley_player.global_position = level.to_global(Vector2(784.0, 471.5))
			var overlapping_mainline_target: Dictionary = level._nearest_target(true)
			var overlapping_mainline_prompt := str(level.get_frm_ui_context().get("prompt", ""))
			check("actionable CH0068 objective keeps E priority when optional sparring overlaps",
				level._objective_target_id() == "answer_poisoned_elder_bell"
				and str(overlapping_mainline_target.get("id", "")) == "answer_poisoned_elder_bell"
				and overlapping_mainline_prompt.contains("求医处"))
			valley_player.global_position = saved_position
			level.campaign.set_chapter(sparring_chapter_id)
			level.campaign.flags = sparring_flags
			level._refresh_hud()
			if objective_map != null:
				objective_map._refresh_host_landmarks()
		if level.map_id == "frm_map_rural_village":
			var village_clue_id := exploration.get_discovery_target_ids()[0]
			var village_clue := level._target_by_id(village_clue_id)
			var uncle_target := level._target_by_id("third_uncle")
			var clue_position: Vector2 = exploration.get_discovery_position("creek_stones")
			var player: PlayerEntity = Globals.get_player(1)
			check("existing stable village clue is within the third-uncle proximity window", not village_clue.is_empty() and not uncle_target.is_empty() and clue_position.distance_to(uncle_target.position) <= 62.0)
			var original_player_position := player.global_position
			player.global_position = level.to_global(uncle_target.position)
			var uncle_selected := str(level._nearest_target().get("id", "")) == "third_uncle"
			player.global_position = level.to_global(clue_position)
			var clue_selected := str(level._nearest_target().get("id", "")) == village_clue_id
			player.global_position = original_player_position
			check("NPC and nearby discovery prompts each win at their own interaction point", uncle_selected and clue_selected)
			var duplicate_landmark := false
			for landmark: Dictionary in level.map_art.landmarks:
				if str(landmark.get("label", "")).begins_with("探寻：") or str(landmark.get("label", "")).begins_with("已记："):
					duplicate_landmark = true
			var clue_text_width := ThemeDB.fallback_font.get_string_size("E · 探寻：溪边旧石刻", HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			var uncle_text_width := ThemeDB.fallback_font.get_string_size(str(uncle_target.label), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			var clue_label_rect := Rect2(clue_position + Vector2(13, -20), Vector2(clue_text_width, 14))
			var uncle_label_rect := Rect2(uncle_target.position + Vector2(14, -20), Vector2(uncle_text_width, 14))
			check("nearby clue is drawn once and its prompt does not collide with the NPC label", not duplicate_landmark and not clue_label_rect.intersects(uncle_label_rect))
		if level.map_id == "u3_frm_map_hidden_ravine":
			check("ravine has a deliberate set of colliding thorn obstacles", exploration.get_collision_rects().size() == 6)
			var return_route := level.transfers.get_node_or_null("Route_return_to_mo") as Transfer
			check("ravine return sign leads to the existing Mo ritual room", return_route != null and return_route.level_path == "res://scenes/levels/frm_mo_ritual_room.tscn" and return_route.destination_name == "RitualFromRavine")
			var arrival := level.transfers.get_node_or_null("RavineFromPool") as Marker2D
			check("normal pool entrance lands inside the ravine boundary", arrival != null and Rect2(Vector2.ZERO, Vector2(1024, 576)).has_point(arrival.position))
			check("ravine confrontation return remains gated by practiced step and sixth layer", not level._route_is_open("mo_confrontation"))
		if level.map_id == "u3_frm_map_hidden_pool":
			var ravine_entry := level.transfers.get_node_or_null("Route_enter_hidden_ravine") as Transfer
			check("hidden pool keeps the existing gated ravine entry", ravine_entry != null and ravine_entry.level_path == "res://scenes/levels/frm_hidden_ravine.tscn" and not level._route_is_open("hidden_ravine"))
		if level.map_id == "frm_map_shenshou_valley":
			check("Peak visit remains locked before the first-layer milestone", not level._route_is_open("red_water_peak"))
		if level.map_id == "frm_map_red_water_peak":
			check("Peak return uses the existing valley scene and arrival marker", _transfer_is(level, "Route_return_to_shenshou_valley", "res://scenes/levels/frm_shenshou_valley.tscn", "ValleyFromPeak"))
			var viewport_size := get_viewport().get_visible_rect().size
			var safe_band := exploration._navigation_visible_area(viewport_size)
			check("Peak route badges avoid the top HUD and bottom action bar safe bands",
				exploration._route_badge_rect_fits_safe_area(
					Rect2(safe_band.position, Vector2(80.0, 22.0)), viewport_size)
				and not exploration._route_badge_rect_fits_safe_area(
					Rect2(Vector2(safe_band.position.x, 8.0), Vector2(80.0, 22.0)), viewport_size)
				and not exploration._route_badge_rect_fits_safe_area(
					Rect2(Vector2(safe_band.position.x, safe_band.end.y + 1.0), Vector2(80.0, 22.0)), viewport_size))
			var return_route := level.transfers.get_node_or_null("Route_return_to_shenshou_valley") as Transfer
			var return_landmark: Dictionary = {}
			for landmark: Dictionary in level.map_art.landmarks:
				if str(landmark.get("id", "")) == "return_to_shenshou_valley":
					return_landmark = landmark
					break
			check("Peak return landmark stays attached to its canonical Host route coordinate",
				return_route != null and return_route.position == Vector2(164, 494)
				and return_landmark.get("position", Vector2.ZERO) == Vector2(164, 494))
			var return_label_layout := level.map_art._landmark_label_layout(return_landmark, true)
			var return_label_rect: Rect2 = return_label_layout.get("rect", Rect2())
			check("Peak return keeps an E plaque above the bottom HUD without owning navigation focus",
				level.map_art._is_peak_return_route(return_landmark)
				and not level.map_art._should_draw_landmark_label(return_landmark)
				and str(return_label_layout.get("text", "")) == "E · 返回神手谷"
				and return_label_rect.position.y >= 8.0 and return_label_rect.end.y <= 456.0)

	# Discovery requests stay Host-authoritative and remain local to this map;
	# returning to the same map restores the accepted player note.
	level = await _load_level("res://scenes/levels/frm_hidden_ravine.tscn")
	var ravine_map := await _mount_component(level)
	if level == null or ravine_map == null:
		check("ravine discovery fixture loads", false)
		_finish()
		return
	var ravine_discovery_id := ravine_map.get_discovery_ids()[0]
	ravine_map.set_discovered_ids([ravine_discovery_id, ravine_discovery_id, "invented_reward"])
	check("loaded discovery facts are map-local, known-only, and unique", ravine_map._known_discoveries == [ravine_discovery_id])
	ravine_map.set_discovered_ids([])
	check("Host cannot mark a discovery without an outstanding local request", not ravine_map.resolve_discovery_request(ravine_map.map_id, ravine_discovery_id, true) and ravine_map._known_discoveries.is_empty())
	check("unknown discovery ids cannot be accepted", not ravine_map.resolve_discovery_request(ravine_map.map_id, "invented_reward", true) and ravine_map._known_discoveries.is_empty())
	check("ravine rejects a discovery response for a different map", not ravine_map.resolve_discovery_request("frm_map_shenshou_valley", ravine_discovery_id, true) and ravine_map._known_discoveries.is_empty())
	var route_backup := ravine_map._routes[1].duplicate()
	var disconnected_route := route_backup.duplicate()
	disconnected_route[0] += Vector2(24, 0)
	ravine_map._routes[1] = disconnected_route
	var disconnected_audit: Dictionary = ravine_map.navigation_audit([])
	check("navigation audit rejects an alternate route with a disconnected entrance", not bool(disconnected_audit.routes_connected))
	ravine_map._routes[1] = route_backup
	var out_of_bounds_route := route_backup.duplicate()
	out_of_bounds_route[1] = Vector2(-40, 165)
	ravine_map._routes[1] = out_of_bounds_route
	var bounds_audit: Dictionary = ravine_map.navigation_audit([])
	check("navigation audit rejects route geometry outside the playable bounds", not bool(bounds_audit.route_points_in_bounds))
	ravine_map._routes[1] = route_backup
	var ravine_host_handler := Callable(self, "_on_discovery_requested").bind(ravine_map)
	ravine_map.discovery_requested.disconnect(ravine_host_handler)
	check("ravine can submit its local discovery for Host review", ravine_map._request_discovery(ravine_discovery_id) and ravine_map.is_discovery_pending(ravine_discovery_id))
	check("a repeated request while Host review is pending is ignored", not ravine_map._request_discovery(ravine_discovery_id) and ravine_map._pending_discoveries.size() == 1)
	check("rejected ravine discovery remains unknown", ravine_map.resolve_discovery_request(ravine_map.map_id, ravine_discovery_id, false) and ravine_map._known_discoveries.is_empty() and not ravine_map.is_discovery_pending(ravine_discovery_id))
	check("rejected discovery does not show an acceptance pulse", ravine_map._discovery_pulse_id.is_empty() and is_zero_approx(ravine_map._discovery_pulse_remaining))
	check("rejected discovery does not show a confirmation", ravine_map._discovery_notice_id.is_empty() and not ravine_map._discovery_notice_panel.visible)
	ravine_map.discovery_requested.connect(ravine_host_handler)
	check("Host accepts the ravine find through the nearby interaction", await _interact(level, ravine_map.get_discovery_target_ids()[0]) and host_facts.get(level.map_id, []).has(ravine_discovery_id))
	check("accepted discovery starts a brief visual confirmation pulse", ravine_map._discovery_pulse_id == ravine_discovery_id and ravine_map._discovery_pulse_remaining > 0.0)
	check("accepted discovery shows a named transient confirmation", ravine_map._discovery_notice_id == ravine_discovery_id and ravine_map._discovery_notice_remaining > 0.0 and ravine_map._discovery_notice_panel.visible and not ravine_map._discovery_notice_label.text.is_empty())
	var accepted_pulse_remaining := ravine_map._discovery_pulse_remaining
	var accepted_notice_remaining := ravine_map._discovery_notice_remaining
	check("a stale duplicate Host response cannot restart the accepted pulse", not ravine_map.resolve_discovery_request(ravine_map.map_id, ravine_discovery_id, true) and ravine_map._known_discoveries == [ravine_discovery_id] and ravine_map._discovery_pulse_remaining <= accepted_pulse_remaining)
	check("a stale duplicate Host response cannot restart the discovery confirmation", ravine_map._discovery_notice_remaining <= accepted_notice_remaining)
	ravine_map._process(ravine_map.DISCOVERY_NOTICE_DURATION)
	check("discovery confirmation clears after its brief timeout", ravine_map._discovery_notice_id.is_empty() and not ravine_map._discovery_notice_panel.visible)
	var restoration_probe_id := ravine_map.get_discovery_ids()[1]
	ravine_map.discovery_requested.disconnect(ravine_host_handler)
	var restoration_probe_requested := ravine_map._request_discovery(restoration_probe_id)
	var restoration_probe_accepted := ravine_map.resolve_discovery_request(ravine_map.map_id, restoration_probe_id, true)
	var confirmation_active_before_restore := ravine_map._discovery_notice_id == restoration_probe_id and ravine_map._discovery_notice_panel.visible
	ravine_map.set_discovered_ids([ravine_discovery_id])
	check("Host restore clears an active discovery confirmation", restoration_probe_requested and restoration_probe_accepted and confirmation_active_before_restore and ravine_map._discovery_notice_id.is_empty() and not ravine_map._discovery_notice_panel.visible and ravine_map._known_discoveries == [ravine_discovery_id])
	level = await _load_level("res://scenes/levels/frm_hidden_ravine.tscn")
	ravine_map = await _mount_component(level)
	check("returning to the ravine reapplies only the accepted local find", ravine_map != null and ravine_map._known_discoveries == [ravine_discovery_id])
	check("Continue restoration does not replay a transient discovery pulse", ravine_map != null and ravine_map._discovery_pulse_id.is_empty() and is_zero_approx(ravine_map._discovery_pulse_remaining))
	check("Continue restoration does not replay a transient discovery confirmation", ravine_map != null and ravine_map._discovery_notice_id.is_empty() and not ravine_map._discovery_notice_panel.visible)

	# Use a real existing FRM transfer in both directions. The runner acts as an
	# explicit Host adapter so the map itself remains persistence-agnostic.
	level = await _load_level("res://scenes/levels/frm_shenshou_valley.tscn")
	var valley_map := await _mount_component(level)
	if level == null or valley_map == null:
		check("valley return fixture loads", false)
		_finish()
		return
	var campaign := level.campaign as FRMCampaignState
	var completed_valley_steps := [
		"frm_zhang_tie_meal", "frm_mo_medicine_instruction", "frm_gathered_herbs",
		"frm_medicine_studied", "frm_basic_dummy_practice", "frm_formula_instruction",
		"frm_formula_exam_passed", "frm_first_layer_passed"
	]
	var valley_route_ready := true
	for step: String in completed_valley_steps:
		valley_route_ready = campaign.set_flag(step) and valley_route_ready
	campaign.formula_sessions = 4
	check("test fixture opens the existing Peak visit gate after the Valley route", valley_route_ready)
	check("test fixture keeps the existing first-layer fact internally consistent", campaign.set_flag("frm_formal_disciple"))
	DataManager.save_level_data()
	var discovery_target := valley_map.get_discovery_target_ids()[0]
	check("Host accepts a local discovery request", await _interact(level, discovery_target) and host_facts.get(level.map_id, []).size() == 1)
	check("accepted discovery starts the visual cue and duplicate request is ignored", valley_map._known_discoveries.size() == 1 and valley_map._discovery_pulse_id == "spring_runoff" and not await _interact(level, discovery_target))
	check("accepted valley discovery shows its local confirmation", valley_map._discovery_notice_id == "spring_runoff" and valley_map._discovery_notice_panel.visible)
	var chapter_before := campaign.chapter_id
	var layer_before := campaign.changchun_gong_layer
	var valley_node_count_before := _count_nodes(get_tree().root)
	var valley_audio_count_before := _count_audio_nodes(get_tree().root)
	var load_start_connections_before: int = SceneManager.load_start.get_connections().size()
	var scene_added_connections_before: int = SceneManager.scene_added.get_connections().size()
	var transfer_start_observer := Callable(self, "_record_transfer_start")
	var transfer_complete_observer := Callable(self, "_record_transfer_complete")
	var scene_load_failure_observer := Callable(self, "_record_scene_load_failure")
	var route_player: PlayerEntity = Globals.get_player(1)
	Globals.transfer_start.connect(transfer_start_observer)
	Globals.transfer_complete.connect(transfer_complete_observer)
	SceneManager.load_failed.connect(scene_load_failure_observer)
	var failed_route := Transfer.new()
	failed_route.level_path = "res://scenes/levels/__g08_missing_scene.tscn"
	failed_route.destination_name = "MissingDestination"
	level.add_child(failed_route)
	var handoff_before_rejection: Dictionary = level.get_data().duplicate(true)
	SceneManager._loading_in_progress = true
	failed_route._transfer_to_level(route_player, failed_route.level_path)
	SceneManager._loading_in_progress = false
	check("a transfer rejected while busy does not register callbacks or mutate the saved arrival", SceneManager.load_start.get_connections().size() == load_start_connections_before and SceneManager.scene_added.get_connections().size() == scene_added_connections_before and level.get_data() == handoff_before_rejection and _transfer_start_events == 0 and _transfer_complete_events == 0)
	failed_route._transfer_to_level(route_player, failed_route.level_path)
	for _frame in range(900):
		if not _scene_load_failure_events.is_empty() and not SceneManager._loading_in_progress:
			break
		await get_tree().process_frame
	var failed_load: Dictionary = _scene_load_failure_events.back() if not _scene_load_failure_events.is_empty() else {}
	check("an invalid map transfer reports its failed path after cleanup", failed_load.get("path", "") == failed_route.level_path and failed_load.get("reason", "") == "invalid")
	check("a failed map transfer returns to the same live Valley with loading resources released", Globals.get_current_level() == level and not SceneManager._loading_in_progress and SceneManager._loading_screen == null and SceneManager._load_progress_timer == null)
	check("a failed map transfer restores the prior arrival data and balances player control signals", level.get_data() == handoff_before_rejection and _transfer_start_events == 1 and _transfer_complete_events == 1)
	check("a failed transfer releases its temporary SceneManager callbacks", SceneManager.load_start.get_connections().size() == load_start_connections_before and SceneManager.scene_added.get_connections().size() == scene_added_connections_before)
	_transfer_start_events = 0
	_transfer_complete_events = 0
	failed_route.queue_free()
	await get_tree().process_frame
	check("standard route travels Valley to Peak", await _travel(level, "visit_red_water_peak", "frm_map_red_water_peak"))
	check("one Valley-to-Peak transfer emits one start and one completion", _transfer_start_events == 1 and _transfer_complete_events == 1)
	level = Globals.get_current_level() as FRMWorldLevel
	var peak_map := await _mount_component(level)
	check("Peak map has independent local discoveries", peak_map != null and peak_map.map_id == "frm_map_red_water_peak")
	check("standard return route travels Peak to Valley", await _travel(level, "return_to_shenshou_valley", "frm_map_shenshou_valley"))
	check("one Peak-to-Valley transfer adds exactly one start and one completion", _transfer_start_events == 2 and _transfer_complete_events == 2)
	check("completed region changes release their SceneManager callbacks", SceneManager.load_start.get_connections().size() == load_start_connections_before and SceneManager.scene_added.get_connections().size() == scene_added_connections_before)
	var stable_valley_node_count := _count_nodes(get_tree().root)
	var stable_valley_audio_count := _count_audio_nodes(get_tree().root)
	print("FRM_TRANSFER_SOAK_COUNTS cycle=1 nodes=", stable_valley_node_count, " initial=", valley_node_count_before, " audio=", stable_valley_audio_count, " initial_audio=", valley_audio_count_before)
	check("returning to the same Valley releases or retains only its stable node set", stable_valley_node_count <= valley_node_count_before)
	check("returning to the same Valley does not grow its audio-player set", stable_valley_audio_count <= valley_audio_count_before)
	level = Globals.get_current_level() as FRMWorldLevel
	for round_trip in range(2, 6):
		var reached_peak := await _travel(level, "visit_red_water_peak", "frm_map_red_water_peak")
		check("repeat route %d reaches Peak once" % round_trip, reached_peak)
		level = Globals.get_current_level() as FRMWorldLevel
		var returned_to_valley := await _travel(level, "return_to_shenshou_valley", "frm_map_shenshou_valley")
		check("repeat route %d returns to Valley once" % round_trip, returned_to_valley)
		level = Globals.get_current_level() as FRMWorldLevel
		check("repeat route %d emits exactly one start/completion per region change" % round_trip, _transfer_start_events == round_trip * 2 and _transfer_complete_events == round_trip * 2)
		var repeated_node_count := _count_nodes(get_tree().root)
		var repeated_audio_count := _count_audio_nodes(get_tree().root)
		print("FRM_TRANSFER_SOAK_COUNTS cycle=", round_trip, " nodes=", repeated_node_count, "/", stable_valley_node_count, " audio=", repeated_audio_count, "/", stable_valley_audio_count)
		check("repeat route %d releases SceneManager callbacks" % round_trip, SceneManager.load_start.get_connections().size() == load_start_connections_before and SceneManager.scene_added.get_connections().size() == scene_added_connections_before)
		check("repeat route %d releases temporary nodes" % round_trip, repeated_node_count == stable_valley_node_count)
		check("repeat route %d releases temporary audio players" % round_trip, repeated_audio_count == stable_valley_audio_count)
	level = Globals.get_current_level() as FRMWorldLevel
	valley_map = await _mount_component(level)
	campaign = level.campaign as FRMCampaignState
	check("Host reapplies the accepted Valley discovery on return", valley_map != null and valley_map._known_discoveries.size() == 1 and valley_map._known_discoveries[0] == "spring_runoff")
	check("map return preserves existing chapter and cultivation facts", campaign.chapter_id == chapter_before and campaign.changchun_gong_layer == layer_before and campaign.has_flag("frm_formal_disciple") and campaign.has_flag("frm_first_layer_passed"))
	var player: PlayerEntity = Globals.get_player(1)
	var player_start := player.global_position if player != null else Vector2.ZERO
	var original_targets: Array = level.targets.duplicate(true)
	level.targets.clear()
	level.targets.append({
		"id": "lane_test_destination",
		"label": "测试路标",
		"position": Vector2(976, 288),
		"color": Color("e1bd70")
	})
	valley_map._refresh_host_landmarks()
	if player != null:
		player.global_position = level.to_global(Vector2(512, 288))
		player.velocity = Vector2.ZERO
	await _wait_frames(30)
	valley_map._update_navigation_hint()
	check("nearest world objective is selected and highlighted on its landmark", valley_map._navigation_target_id == "lane_test_destination" and level.map_art.navigation_target_id == "lane_test_destination")
	check("only the current navigation landmark retains a full map label",
		level.map_art._should_draw_landmark_label({"id": "lane_test_destination"})
		and not level.map_art._should_draw_landmark_label({"id": "future_story_target"}))
	var long_objective_label := "返乡后查看家书与多年后的记述（CH0096–0099）"
	var objective_label_layout := level.map_art._landmark_label_layout({
		"id": "lane_test_destination",
		"label": long_objective_label,
		"position": Vector2(976, 288)
	})
	var objective_label_text := str(objective_label_layout.get("text", ""))
	var objective_label_rect: Rect2 = objective_label_layout.get("rect", Rect2())
	var objective_label_size := int(objective_label_layout.get("font_size", 0))
	var objective_label_text_width := ThemeDB.fallback_font.get_string_size(
		objective_label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, objective_label_size).x
	check("focused objective label stays in map bounds and fits its high-contrast plaque",
		objective_label_size == 13 and objective_label_text.ends_with("…")
		and objective_label_rect.position.x >= 8.0 and objective_label_rect.end.x <= 1016.0
		and objective_label_rect.position.y >= 8.0 and objective_label_rect.end.y <= 568.0
		and objective_label_text_width <= objective_label_rect.size.x - 14.0)
	var edge_center := valley_map._navigation_panel.position + valley_map._navigation_panel.size * 0.5
	var center_bounds := valley_map._navigation_panel_center_bounds(get_viewport().get_visible_rect().size, valley_map._navigation_panel.size)
	var cue_inside_safe_bounds := edge_center.x >= center_bounds.position.x and edge_center.x <= center_bounds.end.x and edge_center.y >= center_bounds.position.y and edge_center.y <= center_bounds.end.y
	check("off-camera objective shows an inward-facing edge cue inside the HUD-safe camera area", valley_map._navigation_panel.visible and valley_map._navigation_direction.text == "→" and cue_inside_safe_bounds)
	valley_map._navigation_hint_remaining = 0.0
	valley_map._update_navigation_hint()
	check("off-camera objective keeps its edge cue visible while the player pauses", valley_map._navigation_panel.visible)
	# Keep the clear-view fixture close to the player after the camera has settled
	# near the map center, so viewport bounds do not turn it into an edge cue.
	level.targets[0]["position"] = level.to_local(player.global_position) + Vector2(24, 0)
	valley_map._refresh_host_landmarks()
	await _wait_frames(2)
	valley_map._update_navigation_hint()
	check("edge cue yields to the landmark when the objective is in the clear camera area", not valley_map._navigation_panel.visible and level.map_art.navigation_target_id == "lane_test_destination")
	var target_screen: Vector2 = get_viewport().get_canvas_transform() * level.to_global(level.targets[0]["position"])
	var overlay_fixture := Control.new()
	overlay_fixture.name = "NavigationTargetOverlayFixture"
	overlay_fixture.set_anchors_preset(Control.PRESET_TOP_LEFT)
	overlay_fixture.position = Vector2(0.0, center_bounds.get_center().y - 36.0)
	overlay_fixture.size = Vector2(target_screen.x + 8.0, 72.0)
	overlay_fixture.add_to_group("frm_navigation_overlay_obstacle")
	valley_map._navigation_panel.get_parent().add_child(overlay_fixture)
	var target_is_covered := valley_map._navigation_target_is_overlay_obscured(target_screen)
	valley_map._navigation_hint_remaining = 0.0
	valley_map._update_navigation_hint()
	var covered_hint_rect := valley_map._navigation_panel.get_global_rect()
	check("an on-screen objective covered by a HUD overlay shows its navigation cue",
	target_is_covered and valley_map._navigation_panel.visible and valley_map._navigation_target_label.text == "测试路标")
	valley_map._navigation_hint_remaining = 0.0
	valley_map._update_navigation_hint()
	check("HUD-covered objective keeps its cue visible while the player pauses",
		valley_map._navigation_panel.visible and valley_map._navigation_hint_remaining == 0.0)
	check("covered-objective cue relocates clear of the covering HUD within safe bounds",
		center_bounds.has_point(covered_hint_rect.get_center())
		and not covered_hint_rect.intersects(overlay_fixture.get_global_rect()))
	valley_map._navigation_panel.get_parent().remove_child(overlay_fixture)
	overlay_fixture.free()
	check("map zoom follows the visible bindings, stays bounded, and keeps navigation readable", await _check_map_zoom_and_navigation(level, valley_map))
	var legend_panel := valley_map.get_node_or_null("ExplorationLegend/Screen/LegendPanel") as Control
	if legend_panel != null:
		legend_panel.show()
		var legend_target_screen := legend_panel.get_global_rect().get_center()
		check("visible legend participates in objective HUD occlusion without registering the navigation cue",
			legend_panel.is_in_group("frm_navigation_overlay_obstacle")
			and not valley_map._navigation_panel.is_in_group("frm_navigation_overlay_obstacle")
			and valley_map._navigation_target_is_overlay_obscured(legend_target_screen))
		var left_edge_center := center_bounds.position
		var adjusted_center: Vector2 = valley_map._navigation_hint_center_avoiding_overlays(left_edge_center, center_bounds)
		var adjusted_rect := Rect2(adjusted_center - valley_map._navigation_panel.size * 0.5, valley_map._navigation_panel.size)
		check("left-edge navigation cue avoids the open legend within the HUD-safe bounds",
			adjusted_center.x >= center_bounds.position.x and adjusted_center.x <= center_bounds.end.x
			and adjusted_center.y >= center_bounds.position.y and adjusted_center.y <= center_bounds.end.y
			and not adjusted_rect.intersects(legend_panel.get_global_rect()))
		legend_panel.hide()
		check("hidden legend does not occlude an objective at its former screen position",
			not valley_map._navigation_target_is_overlay_obscured(legend_target_screen))
		var closed_legend_center: Vector2 = valley_map._navigation_hint_center_avoiding_overlays(left_edge_center, center_bounds)
		check("closed legend leaves the edge cue at its original position", closed_legend_center.distance_squared_to(left_edge_center) < 0.001)
		valley_map._discovery_notice_id = "spring_runoff"
		valley_map._discovery_notice_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
		valley_map._discovery_notice_panel.position = Vector2(160.0, 146.0)
		valley_map._discovery_notice_panel.size = Vector2(320.0, 36.0)
		valley_map._discovery_notice_panel.visible = true
		var discovery_target_screen := valley_map._discovery_notice_panel.get_global_rect().get_center()
		check("visible discovery confirmation participates in objective HUD occlusion",
			valley_map._discovery_notice_panel.is_in_group("frm_navigation_overlay_obstacle")
			and valley_map._navigation_target_is_overlay_obscured(discovery_target_screen))
		var compact_bounds := valley_map._navigation_panel_center_bounds(Vector2(640.0, 360.0), valley_map._navigation_panel.size)
		var compact_edge_center := compact_bounds.position
		var compact_adjusted_center: Vector2 = valley_map._navigation_hint_center_avoiding_overlays(compact_edge_center, compact_bounds)
		var compact_hint_rect := Rect2(compact_adjusted_center - valley_map._navigation_panel.size * 0.5, valley_map._navigation_panel.size)
		check("compact viewport edge cue moves clear of the active discovery confirmation",
			compact_adjusted_center.x >= compact_bounds.position.x and compact_adjusted_center.x <= compact_bounds.end.x
			and compact_adjusted_center.y >= compact_bounds.position.y and compact_adjusted_center.y <= compact_bounds.end.y
			and not compact_hint_rect.intersects(valley_map._discovery_notice_panel.get_global_rect()))
		valley_map._discovery_notice_panel.visible = false
		check("hidden discovery confirmation does not occlude an objective at its former screen position",
			not valley_map._navigation_target_is_overlay_obscured(discovery_target_screen))
		valley_map._discovery_notice_id = ""
		valley_map._discovery_notice_remaining = 0.0
		valley_map._position_discovery_notice_panel()
		var practice_objective_obstacle := Control.new()
		practice_objective_obstacle.name = "PracticeObjectiveAvoidanceFixture"
		practice_objective_obstacle.position = Vector2(488.0, 96.0)
		practice_objective_obstacle.size = Vector2(144.0, 132.0)
		practice_objective_obstacle.add_to_group("frm_navigation_overlay_obstacle")
		valley_map._navigation_panel.get_parent().add_child(practice_objective_obstacle)
		var objective_edge_center := Vector2(compact_bounds.end.x, compact_bounds.get_center().y)
		var objective_adjusted_center: Vector2 = valley_map._navigation_hint_center_avoiding_overlays(objective_edge_center, compact_bounds)
		var objective_hint_rect := Rect2(objective_adjusted_center - valley_map._navigation_panel.size * 0.5, valley_map._navigation_panel.size)
		check("edge cue moves clear of a visible practice objective overlay",
			objective_adjusted_center.x >= compact_bounds.position.x and objective_adjusted_center.x <= compact_bounds.end.x
			and objective_adjusted_center.y >= compact_bounds.position.y and objective_adjusted_center.y <= compact_bounds.end.y
			and not objective_hint_rect.intersects(practice_objective_obstacle.get_global_rect()))
		valley_map._navigation_panel.get_parent().remove_child(practice_objective_obstacle)
		practice_objective_obstacle.free()
		legend_panel.show()
		var cramped_bounds := Rect2(left_edge_center - Vector2(1.0, 1.0), Vector2(2.0, 2.0))
		var unavailable_center: Vector2 = valley_map._navigation_hint_center_avoiding_overlays(left_edge_center, cramped_bounds)
		check("no safe placement returns the hide-cue sentinel", unavailable_center.x < 0.0 and unavailable_center.y < 0.0)
		legend_panel.hide()
	else:
		check("exploration legend is available for navigation overlap regression", false)
	var original_practice_target: Dictionary = {}
	for original_target: Variant in original_targets:
		if original_target is Dictionary and str(original_target.get("id", "")) == "g08_optional_practice":
			original_practice_target = original_target.duplicate(true)
			break
	var real_practice_panel := level.get("_practice_loadout_panel") as PanelContainer
	var real_practice_player: PlayerEntity = Globals.get_player(1)
	var practice_overlay_flags_before := level.campaign.flags.duplicate(true)
	var practice_overlay_targets_before: Array = level.targets.duplicate(true)
	var practice_overlay_player_before := real_practice_player.global_position if real_practice_player != null else Vector2.ZERO
	var practice_overlay_viewport := get_viewport()
	var practice_overlay_viewport_before: Vector2i = practice_overlay_viewport.size
	if real_practice_panel != null and real_practice_player != null and not original_practice_target.is_empty():
		practice_overlay_viewport.size = Vector2i(640, 360)
		level.targets.clear()
		level.targets.append(original_practice_target.duplicate(true))
		level.campaign.set_flag("frm_basic_dummy_practice", false)
		real_practice_player.global_position = level.to_global(original_practice_target.position)
		level._refresh_practice_loadout_hud(real_practice_player)
		if valley_map != null:
			valley_map._refresh_host_landmarks()
		await _wait_frames(3)
		var real_practice_rect := real_practice_panel.get_global_rect()
		var real_practice_map := level.exploration_map as FRMExplorationMap
		var real_navigation_panel := real_practice_map._navigation_panel if real_practice_map != null else null
		if real_practice_map != null:
			real_practice_map._fit_navigation_hint_panel()
		real_practice_rect = real_practice_panel.get_global_rect()
		var overlay_center_bounds := real_practice_map._navigation_panel_center_bounds(Vector2(practice_overlay_viewport.size), real_navigation_panel.size) if real_practice_map != null else Rect2()
		var normal_hint_center := real_practice_rect.get_center()
		var hidden_practice_center := real_practice_map._navigation_hint_center_avoiding_overlays(normal_hint_center, overlay_center_bounds) if real_practice_map != null else Vector2(-1, -1)
		var hidden_practice_is_not_an_obstacle := not real_practice_panel.visible \
			and real_practice_panel.is_in_group("frm_navigation_overlay_obstacle")
		level.campaign.set_flag("frm_basic_dummy_practice")
		level._refresh_practice_loadout_hud(real_practice_player)
		if valley_map != null:
			valley_map._refresh_host_landmarks()
		await _wait_frames(3)
		real_practice_rect = real_practice_panel.get_global_rect()
		var actual_target_screen: Vector2 = get_viewport().get_canvas_transform() * level.to_global(original_practice_target.position)
		var real_card_detected_as_overlay := real_practice_map != null and real_practice_panel.visible \
			and real_practice_panel.is_in_group("frm_navigation_overlay_obstacle") \
			and real_practice_map._navigation_target_is_overlay_obscured(real_practice_rect.get_center())
		var actual_player_screen: Vector2 = get_viewport().get_canvas_transform() * real_practice_player.global_position
		var expected_hint_center := Vector2.ZERO
		var expected_safe_hint_center := Vector2(-1, -1)
		if real_practice_map != null:
			expected_hint_center = Vector2(
				clampf(actual_target_screen.x, overlay_center_bounds.position.x, overlay_center_bounds.end.x),
				clampf(actual_target_screen.y, overlay_center_bounds.position.y, overlay_center_bounds.end.y))
			var expected_target_delta := actual_target_screen - actual_player_screen
			if absf(expected_target_delta.x) >= absf(expected_target_delta.y):
				expected_hint_center.x = overlay_center_bounds.position.x if expected_target_delta.x >= 0.0 else overlay_center_bounds.end.x
			else:
				expected_hint_center.y = overlay_center_bounds.position.y if expected_target_delta.y >= 0.0 else overlay_center_bounds.end.y
			expected_safe_hint_center = real_practice_map._navigation_hint_center_avoiding_overlays(
				expected_hint_center, overlay_center_bounds, actual_player_screen)
		var safe_hint_rect := Rect2(expected_safe_hint_center - real_navigation_panel.size * 0.5, real_navigation_panel.size) if expected_safe_hint_center.x >= 0.0 and real_navigation_panel != null else Rect2()
		var expected_hint_is_clear_or_suppressed := expected_safe_hint_center.x < 0.0 or not safe_hint_rect.intersects(real_practice_rect)
		if real_practice_map != null:
			real_practice_map._navigation_hint_remaining = 0.0
			real_practice_map._update_navigation_hint()
		var actual_hint_rect := real_navigation_panel.get_global_rect() if real_navigation_panel != null else Rect2()
		var actual_hint_avoids_practice_card := real_practice_map != null \
			and (not real_navigation_panel.visible or not actual_hint_rect.intersects(real_practice_rect))
		if not (real_card_detected_as_overlay and expected_hint_is_clear_or_suppressed and actual_hint_avoids_practice_card):
			print("FRM_PRACTICE_OVERLAY_DIAG ", {
				"card_visible": real_practice_panel.visible,
				"card_group": real_practice_panel.is_in_group("frm_navigation_overlay_obstacle"),
				"card_rect": real_practice_rect,
				"target_screen": actual_target_screen,
				"card_center_obscured": real_practice_map != null and real_practice_map._navigation_target_is_overlay_obscured(real_practice_rect.get_center()),
				"navigation_target": real_practice_map._navigation_target_id if real_practice_map != null else "",
				"expected_hint_center": expected_hint_center,
				"expected_safe_hint_center": expected_safe_hint_center,
				"navigation_visible": real_navigation_panel.visible if real_navigation_panel != null else false,
				"navigation_rect": actual_hint_rect,
				"navigation_intersects_card": actual_hint_rect.intersects(real_practice_rect)
			})
		level.campaign.set_flag("frm_basic_dummy_practice", false)
		level._refresh_practice_loadout_hud(real_practice_player)
		if valley_map != null:
			valley_map._refresh_host_landmarks()
		var hidden_hint_center := real_practice_map._navigation_hint_center_avoiding_overlays(normal_hint_center, overlay_center_bounds) if real_practice_map != null else Vector2(-1, -1)
		check("the real Valley READY card registers as an obstacle and the navigation cue relocates or safely hides",
			real_card_detected_as_overlay and expected_hint_is_clear_or_suppressed and actual_hint_avoids_practice_card)
		check("the hidden real READY card stops blocking the navigation cue's normal position",
			hidden_practice_is_not_an_obstacle and not real_practice_panel.visible
			and hidden_hint_center.distance_squared_to(hidden_practice_center) < 0.001)
		level.campaign.flags = practice_overlay_flags_before
		level.targets.clear()
		level.targets.append_array(practice_overlay_targets_before)
		real_practice_player.global_position = practice_overlay_player_before
		level._refresh_practice_loadout_hud(real_practice_player)
		level._refresh_hud()
		if valley_map != null:
			valley_map._refresh_host_landmarks()
		practice_overlay_viewport.size = practice_overlay_viewport_before
		await _wait_frames(2)
	else:
		check("the real Valley practice READY card exists for navigation overlap regression", false)
	level.targets.clear()
	level.targets.append_array(original_targets)
	valley_map._refresh_host_landmarks()
	if player != null:
		player.global_position = player_start
		player.velocity = Vector2.ZERO
	if _soak_seconds > 0:
		await _run_region_performance_soak()
	Globals.transfer_start.disconnect(transfer_start_observer)
	Globals.transfer_complete.disconnect(transfer_complete_observer)
	SceneManager.load_failed.disconnect(scene_load_failure_observer)
	if _collect_runtime_metrics:
		_emit_runtime_metrics()
	await _check_authored_route_failure_rollback()
	_finish()

func _run_cold_route_probe() -> void:
	var source_path := "res://scenes/levels/frm_red_water_peak.tscn"
	var level := await _load_level(source_path)
	if level == null:
		check("cold-route probe mounts Red Water Peak", false)
		return
	var exploration := await _mount_component(level)
	var destination_path := "res://scenes/levels/frm_shenshou_valley.tscn"
	var route := level.transfers.get_node_or_null("Route_return_to_shenshou_valley") as Transfer
	check("cold-route probe destination starts uncached before route interaction", not ResourceLoader.has_cached(destination_path))
	check("cold-route probe route is available from Red Water Peak", exploration != null and route != null and level._route_is_open("return_to_valley"))
	if route == null or exploration == null:
		return
	_cold_route_probe_armed = true
	_cold_route_probe_complete = false
	_cold_route_probe_request_started_usec = -1
	_cold_route_probe_load_started_usec = -1
	_cold_route_probe_midpoint_usec = -1
	_cold_route_probe_cache_before_request = false
	_cold_route_probe_cache_at_load_start = false
	var load_start_callback := Callable(self, "_record_scene_transition_start")
	var load_complete_callback := Callable(self, "_record_scene_transition_complete")
	SceneManager.load_start.connect(load_start_callback)
	SceneManager.load_complete.connect(load_complete_callback)
	var arrived := await _travel(level, "return_to_shenshou_valley", "frm_map_shenshou_valley")
	_cold_route_probe_armed = false
	if SceneManager.load_start.is_connected(load_start_callback):
		SceneManager.load_start.disconnect(load_start_callback)
	if SceneManager.load_complete.is_connected(load_complete_callback):
		SceneManager.load_complete.disconnect(load_complete_callback)
	check("cold-route probe returns from Red Water Peak to Shen Shou Valley", arrived and _cold_route_probe_complete)
	check("cold-route probe captures request, load-start and opaque-midpoint timing boundaries",
		_cold_route_probe_request_started_usec >= 0
		and _cold_route_probe_load_started_usec >= _cold_route_probe_request_started_usec
		and _cold_route_probe_midpoint_usec >= _cold_route_probe_load_started_usec)

func _check_authored_route_failure_rollback() -> void:
	var level := Globals.get_current_level() as FRMWorldLevel
	var exploration := await _mount_component(level)
	if level == null or exploration == null or level.map_id != "frm_map_shenshou_valley":
		check("authored route rollback fixture returns to the Shen Shou Valley", false)
		return
	var campaign := level.campaign as FRMCampaignState
	campaign.set_chapter("u3_frm_gc_valley_physician")
	for flag_id: String in [
		"frm_six_months_later",
		"frm_last_two_layers_found",
		"frm_other_intro_spells_unlearned",
		"frm_medical_duties_taken",
		"frm_private_valley_granted",
		"frm_maid_offer_refused",
		"frm_valley_bell_rule_set"
	]:
		campaign.set_flag(flag_id)
	campaign.set_flag("frm_poisoned_elder_call_received", false)
	campaign.set_flag("frm_li_girl_observed", false)
	campaign.last_map_id = "u3_frm_map_mo_ritual_room"
	var route := level.transfers.get_node_or_null("Route_answer_poisoned_elder_bell") as Transfer
	if route == null:
		check("poisoned-elder authored route exists for failure rollback", false)
		return
	var expected_campaign := campaign.get_data().duplicate(true)
	DataManager.save_level_data()
	var authored_campaign_path := String(campaign.get_path())
	var saved_campaign_before: Dictionary = DataManager.get_node_data(authored_campaign_path).duplicate(true)
	var scene_load_start_count := SceneManager.load_start.get_connections().size()
	var scene_added_count := SceneManager.scene_added.get_connections().size()
	_transfer_start_events = 0
	_transfer_complete_events = 0
	var transfer_start_observer := Callable(self, "_record_transfer_start")
	var transfer_complete_observer := Callable(self, "_record_transfer_complete")
	Globals.transfer_start.connect(transfer_start_observer)
	Globals.transfer_complete.connect(transfer_complete_observer)
	var original_route_parent := route.get_parent()
	original_route_parent.remove_child(route)
	var failing_route := ASYNC_FAILURE_TRANSFER_SCRIPT.new() as Transfer
	failing_route.name = route.name
	failing_route.level_path = route.level_path
	failing_route.destination_name = route.destination_name
	original_route_parent.add_child(failing_route)
	check("poisoned-elder route is initially open and is the active Valley objective", level._route_is_open("poisoned_elder_call") and level._objective_target_id() == "answer_poisoned_elder_bell")
	check("accepted route request schedules an asynchronous map-load failure", await _interact(level, "answer_poisoned_elder_bell"))
	for _frame in range(60):
		if failing_route.failure_emitted:
			break
		await get_tree().process_frame
	var staged_campaign: Dictionary = failing_route.staged_campaign_data
	var expected_after_failure := expected_campaign.duplicate(true)
	expected_after_failure["flags"]["frm_li_girl_observed"] = true
	expected_after_failure["revision"] = int(expected_after_failure["revision"]) + 1
	var saved_campaign_after: Dictionary = DataManager.get_node_data(authored_campaign_path)
	check("failure fixture persisted speculative route state before reporting the late failure", staged_campaign.get("flags", {}).get("frm_poisoned_elder_call_received", false) and staged_campaign.get("last_map_id", "") == "frm_map_shenshou_valley")
	check("failed authored route rolls back its staged fields but keeps an unrelated Host update and the retryable objective", campaign.get_data() == expected_after_failure and level._route_is_open("poisoned_elder_call") and level._objective_target_id() == "answer_poisoned_elder_bell")
	check("failed authored route refreshes the saved campaign node and keeps Valley active", saved_campaign_after == expected_after_failure and saved_campaign_before == expected_campaign and Globals.get_current_level() == level)
	check("failed route rollback runs before the balanced transfer completion and leaves SceneManager idle", _transfer_start_events == 1 and _transfer_complete_events == 1 and not SceneManager._loading_in_progress and SceneManager._loading_screen == null and SceneManager._load_progress_timer == null)
	check("failed route releases its one-shot transfer callback without changing SceneManager callback counts", failing_route.transfer_failed.get_connections().is_empty() and SceneManager.load_start.get_connections().size() == scene_load_start_count and SceneManager.scene_added.get_connections().size() == scene_added_count)
	original_route_parent.remove_child(failing_route)
	failing_route.queue_free()
	original_route_parent.add_child(route)
	await get_tree().process_frame
	check("the restored authored route can be retried and reaches Li Chang Courtyard", await _travel(level, "answer_poisoned_elder_bell", "u3_frm_map_li_chang_courtyard"))
	var arrived := Globals.get_current_level() as FRMWorldLevel
	var arrived_campaign := arrived.campaign as FRMCampaignState if arrived != null else null
	check("successful retry commits its story flag and destination map", arrived_campaign != null and arrived_campaign.has_flag("frm_poisoned_elder_call_received") and arrived_campaign.last_map_id == "frm_map_shenshou_valley")
	check("failed route and successful retry each balance player-control signals", _transfer_start_events == 2 and _transfer_complete_events == 2)
	Globals.transfer_start.disconnect(transfer_start_observer)
	Globals.transfer_complete.disconnect(transfer_complete_observer)
	await _check_stable_valley_route_failure_rollback()

func _check_stable_valley_route_failure_rollback() -> void:
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()
	var level := await _load_level("res://scenes/levels/frm_mo_ritual_room.tscn")
	var exploration := await _mount_component(level)
	if level == null or exploration == null or level.map_id != "u3_frm_map_mo_ritual_room":
		check("stable-Valley rollback fixture loads the existing Mo Ritual Room", false)
		return
	var campaign := level.campaign as FRMCampaignState
	campaign.set_chapter("u3_frm_gc_mo_confrontation")
	campaign.set_protagonist_age_range(15, 15)
	campaign.set_changchun_gong_layer(5)
	campaign.last_map_id = level.map_id
	for flag_id: String in ["frm_ritual_room_destroyed", "frm_quhun_named", "frm_yu_dead"]:
		campaign.set_flag(flag_id)
	var route := level.transfers.get_node_or_null("Route_return_after_six_months") as Transfer
	if route == null:
		check("stable-Valley route exists for failure rollback", false)
		return
	var expected_campaign := campaign.get_data().duplicate(true)
	DataManager.save_level_data()
	var authored_campaign_path := String(campaign.get_path())
	var saved_campaign_before: Dictionary = DataManager.get_node_data(authored_campaign_path).duplicate(true)
	var transfer_start_count_before := SceneManager.load_start.get_connections().size()
	var scene_added_count_before := SceneManager.scene_added.get_connections().size()
	_transfer_start_events = 0
	_transfer_complete_events = 0
	var transfer_start_observer := Callable(self, "_record_transfer_start")
	var transfer_complete_observer := Callable(self, "_record_transfer_complete")
	Globals.transfer_start.connect(transfer_start_observer)
	Globals.transfer_complete.connect(transfer_complete_observer)
	var original_route_parent := route.get_parent()
	original_route_parent.remove_child(route)
	var failing_route := ASYNC_FAILURE_TRANSFER_SCRIPT.new() as Transfer
	failing_route.name = route.name
	failing_route.level_path = route.level_path
	failing_route.destination_name = route.destination_name
	failing_route.unrelated_host_update_flag = ""
	original_route_parent.add_child(failing_route)
	check("stable-Valley route is open before its injected asynchronous failure", level._route_is_open("stable_valley_return"))
	check("stable-Valley route request stages its six-month state", await _interact(level, "return_after_six_months"))
	for _frame in range(60):
		if failing_route.failure_emitted:
			break
		await get_tree().process_frame
	var staged_campaign: Dictionary = failing_route.staged_campaign_data
	var staged_flags: Dictionary = staged_campaign.get("flags", {})
	check("failed stable-Valley fixture persisted staged age, layer, chapter, flag, and map before failure",
		staged_flags.get("frm_six_months_later", false)
		and int(staged_campaign.get("protagonist_age_min", 0)) == 16
		and int(staged_campaign.get("protagonist_age_max", 0)) == 17
		and int(staged_campaign.get("changchun_gong_layer", 0)) == 6
		and str(staged_campaign.get("chapter_id", "")) == "u3_frm_gc_valley_physician"
		and str(staged_campaign.get("last_map_id", "")) == level.map_id)
	var saved_campaign_after: Dictionary = DataManager.get_node_data(authored_campaign_path)
	check("stable-Valley failure restores the original chapter, age, layer, time flag, and map in Host and Save nodes",
		campaign.get_data() == expected_campaign and saved_campaign_after == expected_campaign
		and not campaign.has_flag("frm_six_months_later") and campaign.chapter_id == "u3_frm_gc_mo_confrontation"
		and campaign.protagonist_age_min == 15 and campaign.protagonist_age_max == 15
		and campaign.changchun_gong_layer == 5 and campaign.last_map_id == level.map_id
		and Globals.get_current_level() == level)
	check("stable-Valley rollback leaves its route retryable and the transfer lifecycle balanced",
		level._route_is_open("stable_valley_return") and not level._target_by_id("return_after_six_months").is_empty()
		and _transfer_start_events == 1 and _transfer_complete_events == 1
		and not SceneManager._loading_in_progress and SceneManager._loading_screen == null
		and SceneManager._load_progress_timer == null)
	check("stable-Valley failure releases its one-shot callbacks",
		failing_route.transfer_failed.get_connections().is_empty()
		and SceneManager.load_start.get_connections().size() == transfer_start_count_before
		and SceneManager.scene_added.get_connections().size() == scene_added_count_before)
	original_route_parent.remove_child(failing_route)
	failing_route.queue_free()
	original_route_parent.add_child(route)
	await get_tree().process_frame
	check("restored stable-Valley route retries into the Valley and commits its transition",
		await _travel(level, "return_after_six_months", "frm_map_shenshou_valley"))
	var returned_level := Globals.get_current_level() as FRMWorldLevel
	var returned_campaign := returned_level.campaign as FRMCampaignState if returned_level != null else null
	check("successful stable-Valley retry commits only its intended age, layer, chapter, and time flag",
		returned_campaign != null and returned_campaign.has_flag("frm_six_months_later")
		and returned_campaign.protagonist_age_min == 16 and returned_campaign.protagonist_age_max == 17
		and returned_campaign.changchun_gong_layer == 6
		and returned_campaign.chapter_id == "u3_frm_gc_valley_physician")
	check("stable-Valley failed request and successful retry balance player-control signals",
		_transfer_start_events == 2 and _transfer_complete_events == 2)
	Globals.transfer_start.disconnect(transfer_start_observer)
	Globals.transfer_complete.disconnect(transfer_complete_observer)

func _assert_frozen_route_inventory(level: FRMWorldLevel, scene_path: String) -> void:
	var expected_map_id := str(FROZEN_MAP_IDS_BY_SCENE.get(scene_path, ""))
	check("map is inside the frozen CH0001–CH0099 route scope: " + scene_path, not expected_map_id.is_empty() and level.map_id == expected_map_id and _source_chapters_are_within_frozen_scope(level.source_chapters))
	var expected_ids: Array[String] = []
	for edge: Dictionary in PLAYER_ROUTE_INVENTORY:
		if str(edge.get("source", "")) == level.map_id:
			expected_ids.append(str(edge.get("route_id", "")))
	var actual_ids: Array[String] = []
	for child: Node in level.transfers.get_children():
		if child is Transfer and not child.level_path.is_empty():
			actual_ids.append(str(child.name).trim_prefix("Route_"))
	expected_ids.sort()
	actual_ids.sort()
	check("all authored inter-scene exits are in the frozen player-route inventory: " + level.map_id, actual_ids == expected_ids)
	for edge: Dictionary in PLAYER_ROUTE_INVENTORY:
		if str(edge.get("source", "")) != level.map_id:
			continue
		var route_id := str(edge.get("route_id", ""))
		var route := level.transfers.get_node_or_null("Route_" + route_id) as Transfer
		var route_is_valid := route != null \
			and route.level_path == str(edge.get("scene", "")) \
			and route.destination_name == str(edge.get("arrival", "")) \
			and level._route_transfer_validation_message(route).is_empty()
		check("frozen route has a live destination scene and arrival marker: %s/%s" % [level.map_id, route_id], route_is_valid)

func _assert_frozen_inventory_covers_authored_maps() -> void:
	var authored_scene_paths: Array[String] = []
	var all_authored_scene_paths: Array[String] = []
	var authored_map_ids: Dictionary = {}
	var scan_ok := true
	var levels_dir := DirAccess.open("res://scenes/levels")
	if levels_dir == null:
		check("authored FRM map directory opens for inventory coverage", false)
		return
	var map_id_regex := RegEx.new()
	if map_id_regex.compile("(?m)^map_id\\s*=\\s*\"([^\"]+)\"") != OK:
		check("authored FRM map ID scanner compiles", false)
		return
	for file_name: String in levels_dir.get_files():
		if not file_name.ends_with(".tscn"):
			continue
		var scene_path := "res://scenes/levels/" + file_name
		var scene_source := FileAccess.get_file_as_string(scene_path)
		if not scene_source.contains("path=\"res://scenes/levels/frm_world_base.tscn\""):
			continue
		all_authored_scene_paths.append(scene_path)
		if OPENING_MAP_VARIANTS.has(scene_path) or CONTENT_MAP_TEMPLATES.has(scene_path):
			continue
		authored_scene_paths.append(scene_path)
		var map_id_match := map_id_regex.search(scene_source)
		if map_id_match == null:
			scan_ok = false
			continue
		var map_id := map_id_match.get_string(1)
		if authored_map_ids.has(map_id):
			scan_ok = false
		authored_map_ids[map_id] = scene_path
	authored_scene_paths.sort()
	check("canonical FRM map scenes have unique explicit map IDs", scan_ok)

	var listed_scene_paths: Array[String] = []
	for scene_path: String in MAP_SCENES:
		listed_scene_paths.append(scene_path)
	listed_scene_paths.sort()
	check("frozen scene list covers every canonical FRM map exactly once", listed_scene_paths == authored_scene_paths)

	var classified_scene_paths: Array[String] = []
	classified_scene_paths.append_array(MAP_SCENES)
	for variant_path: Variant in OPENING_MAP_VARIANTS.keys():
		classified_scene_paths.append(str(variant_path))
	for template_path: Variant in CONTENT_MAP_TEMPLATES.keys():
		classified_scene_paths.append(str(template_path))
	classified_scene_paths.sort()
	all_authored_scene_paths.sort()
	check("every authored base scene is a canonical map, opening variant, or explicit non-canon template",
		classified_scene_paths == all_authored_scene_paths)
	_assert_opening_map_variants(all_authored_scene_paths)
	_assert_content_map_templates(all_authored_scene_paths)

	var frozen_map_paths: Array[String] = []
	for scene_path: Variant in FROZEN_MAP_IDS_BY_SCENE.keys():
		frozen_map_paths.append(str(scene_path))
	frozen_map_paths.sort()
	check("frozen map-ID table covers every listed FRM map exactly once", frozen_map_paths == listed_scene_paths)
	var map_ids_are_unique := authored_map_ids.size() == authored_scene_paths.size()
	for map_id: Variant in authored_map_ids.keys():
		var scene_path := str(authored_map_ids[map_id])
		if str(map_id).is_empty() or not FROZEN_MAP_IDS_BY_SCENE.has(scene_path):
			map_ids_are_unique = false
			continue
		if str(FROZEN_MAP_IDS_BY_SCENE[scene_path]) != str(map_id):
			map_ids_are_unique = false
	check("frozen map IDs match every discovered canonical map root", map_ids_are_unique)

	var route_sources_resolve := true
	for edge: Dictionary in PLAYER_ROUTE_INVENTORY:
		if not authored_map_ids.has(str(edge.get("source", ""))):
			route_sources_resolve = false
	check("every frozen route source resolves to an authored FRM map", route_sources_resolve)

func _assert_opening_map_variants(authored_scene_paths: Array[String]) -> void:
	var authored_path_set: Dictionary = {}
	for scene_path: String in authored_scene_paths:
		authored_path_set[scene_path] = true
	var map_id_regex := RegEx.new()
	var source_chapters_regex := RegEx.new()
	var regexes_valid := map_id_regex.compile("(?m)^map_id\\s*=\\s*\"([^\"]+)\"") == OK \
		and source_chapters_regex.compile("(?m)^source_chapters\\s*=\\s*\"([^\"]+)\"") == OK
	var variants_match_canonical_maps := regexes_valid and OPENING_MAP_VARIANTS.size() == 3
	var variants_stay_within_opening_chapters := regexes_valid and OPENING_MAP_VARIANTS.size() == 3
	for variant_path_value: Variant in OPENING_MAP_VARIANTS.keys():
		var variant_path := str(variant_path_value)
		var variant: Dictionary = OPENING_MAP_VARIANTS[variant_path]
		var canonical_scene := str(variant.get("canonical_scene", ""))
		var expected_map_id := str(variant.get("map_id", ""))
		var expected_source_chapters := str(variant.get("source_chapters", ""))
		if not authored_path_set.has(variant_path) or not MAP_SCENES.has(canonical_scene) \
			or not FROZEN_MAP_IDS_BY_SCENE.has(canonical_scene):
			variants_match_canonical_maps = false
			variants_stay_within_opening_chapters = false
			continue
		if not FileAccess.file_exists(variant_path):
			variants_match_canonical_maps = false
			variants_stay_within_opening_chapters = false
			continue
		var scene_source := FileAccess.get_file_as_string(variant_path)
		var map_id_match := map_id_regex.search(scene_source)
		var source_chapters_match := source_chapters_regex.search(scene_source)
		var canonical_map_id := str(FROZEN_MAP_IDS_BY_SCENE.get(canonical_scene, ""))
		var variant_map_id := map_id_match.get_string(1) if map_id_match != null else ""
		var source_chapters := source_chapters_match.get_string(1) if source_chapters_match != null else ""
		if expected_map_id.is_empty() or expected_map_id != canonical_map_id or variant_map_id != expected_map_id:
			variants_match_canonical_maps = false
		if source_chapters != expected_source_chapters or not _source_chapters_within_opening_scope(source_chapters):
			variants_stay_within_opening_chapters = false
	check("opening variants use the canonical frozen geography and map ID", variants_match_canonical_maps)
	check("opening variant source chapters are explicitly frozen within CH0001–CH0010",
		variants_stay_within_opening_chapters)

func _assert_content_map_templates(authored_scene_paths: Array[String]) -> void:
	var authored_path_set: Dictionary = {}
	for scene_path: String in authored_scene_paths:
		authored_path_set[scene_path] = true
	var templates_valid := CONTENT_MAP_TEMPLATES.size() == 1
	for template_path_value: Variant in CONTENT_MAP_TEMPLATES.keys():
		var template_path := str(template_path_value)
		var template: Dictionary = CONTENT_MAP_TEMPLATES[template_path]
		if not authored_path_set.has(template_path) or MAP_SCENES.has(template_path) \
			or OPENING_MAP_VARIANTS.has(template_path) or not FileAccess.file_exists(template_path):
			templates_valid = false
			continue
		var packed := ResourceLoader.load(template_path) as PackedScene
		var consumer := packed.instantiate() as FRMContentMap if packed != null else null
		var profile_ok: bool = consumer != null and consumer.map_profile is FRMContentMapProfile \
			and consumer.map_profile_error(consumer.map_profile).is_empty()
		var identity_ok: bool = profile_ok \
			and consumer.map_profile.map_id == StringName(template.get("map_id", "")) \
			and consumer.map_profile.source_scope == str(template.get("source_scope", "")) \
			and consumer.map_profile.source_scope.to_upper().contains("NOT CANON") \
			and consumer.get_script().resource_path == str(template.get("consumer_script", ""))
		if is_instance_valid(consumer):
			consumer.free()
		if not identity_ok:
			templates_valid = false
	check("the explicit content map template uses its validated data consumer and stays outside canonical IDs/routes",
		templates_valid)

func _source_chapters_within_opening_scope(source_chapters: String) -> bool:
	var chapter_numbers := _chapter_references(source_chapters)
	if chapter_numbers.is_empty():
		return false
	for chapter_number: int in chapter_numbers:
		if chapter_number < 1 or chapter_number > 10:
			return false
	return true

func _source_chapters_are_within_frozen_scope(source_chapters: String) -> bool:
	return _chapter_references_are_within_frozen_scope(source_chapters, true)

func _assert_authored_chapter_scope() -> void:
	check("frozen chapter scanner rejects CH0100 and upper range endpoints", not _chapter_references_are_within_frozen_scope("CH0100; CH0099-0100", false))
	check("frozen chapter scanner rejects malformed five-digit chapter IDs", not _chapter_references_are_within_frozen_scope("CH00100", false))
	check("frozen chapter scanner rejects five-digit bare range endpoints", not _chapter_references_are_within_frozen_scope("CH0098–01000", false))
	check("frozen chapter scanner accepts CH0099 range endpoints", _chapter_references_are_within_frozen_scope("CH0098–0099", false))
	check("quoted numeric chapter gates reject out-of-scope values", not _chapter_numbers_are_within_frozen_scope(_numeric_chapter_gates("{\"available_at\": 100}", "tres")))
	var negative_gate_values: Array[String] = []
	_collect_json_authored_strings({"available_at": -1}, negative_gate_values)
	check("negative JSON chapter gates are rejected as out of scope", not _chapter_references_are_within_frozen_scope(" ".join(negative_gate_values), false))
	var fractional_gate_values: Array[String] = []
	_collect_json_authored_strings({"available_at": 99.5}, fractional_gate_values)
	check("fractional JSON chapter gates are rejected instead of truncated", not _chapter_references_are_within_frozen_scope(" ".join(fractional_gate_values), false))
	var authored_files: Array[String] = []
	var roots_opened := _append_matching_authored_sources("res://scenes/levels", "frm_*.tscn", authored_files)
	roots_opened = _append_matching_authored_sources("res://scenes/nps", "frm_*.tscn", authored_files) and roots_opened
	roots_opened = _append_matching_authored_sources("res://scripts/nps/stages", "frm_*.gd", authored_files) and roots_opened
	roots_opened = _append_matching_authored_sources("res://content/narrative", "frm_*_cues.json", authored_files) and roots_opened
	roots_opened = _append_matching_authored_sources("res://content/characters", "frm_*.tres", authored_files) and roots_opened
	roots_opened = _append_matching_authored_sources("res://dialogues", "frm_*.dialogue", authored_files) and roots_opened
	var world_interactions_path := "res://scripts/frm/frm_world_level.gd"
	if FileAccess.file_exists(world_interactions_path):
		authored_files.append(world_interactions_path)
	else:
		roots_opened = false
	var map_art_path := "res://scripts/frm/frm_map_art.gd"
	if FileAccess.file_exists(map_art_path):
		authored_files.append(map_art_path)
	else:
		roots_opened = false
	authored_files.sort()
	var all_within_scope := roots_opened and not authored_files.is_empty()
	var referenced_value_count := 0
	var violations: Array[String] = []
	for file_path: String in authored_files:
		var source_result := _read_authored_source_text(file_path)
		if not bool(source_result.get("ok", false)):
			all_within_scope = false
			violations.append(file_path + " (read failed: " + str(source_result.get("error", "unknown")) + ")")
			continue
		var source_text := str(source_result.get("text", ""))
		if file_path.get_extension().to_lower() == "json":
			var parser := JSON.new()
			if parser.parse(source_text) != OK:
				all_within_scope = false
				violations.append(file_path + " (invalid JSON)")
				continue
			var authored_strings: Array[String] = []
			_collect_json_authored_strings(parser.data, authored_strings)
			source_text = "\n".join(authored_strings)
		var references := _chapter_references(source_text)
		referenced_value_count += references.size()
		for chapter_number: int in references:
			if chapter_number < 1 or chapter_number > 99:
				all_within_scope = false
				violations.append("%s: CH%04d" % [file_path, chapter_number])
		if file_path.get_extension().to_lower() != "json":
			for chapter_number: int in _numeric_chapter_gates(source_text, file_path.get_extension().to_lower()):
				if chapter_number < 1 or chapter_number > 99:
					all_within_scope = false
					violations.append("%s: chapter gate %d" % [file_path, chapter_number])
	check("runtime authored source inventory is non-empty and readable", roots_opened and not authored_files.is_empty())
	check("runtime authored interactions and story references stay within CH0001–CH0099 (%d references)" % referenced_value_count,
		all_within_scope and referenced_value_count > 0)
	if not violations.is_empty():
		push_error("Frozen authored chapter scope violations: " + "; ".join(violations))

func _read_authored_source_text(file_path: String) -> Dictionary:
	var source_file := FileAccess.open(file_path, FileAccess.READ)
	if source_file == null:
		return {"ok": false, "error": error_string(FileAccess.get_open_error())}
	var expected_length := source_file.get_length()
	var source_bytes := source_file.get_buffer(expected_length)
	var read_error := source_file.get_error()
	source_file.close()
	var read_complete := source_bytes.size() == expected_length
	var source_text := source_bytes.get_string_from_utf8()
	return {"ok": read_error == OK and read_complete, "error": error_string(read_error), "text": source_text}

func _append_matching_authored_sources(directory_path: String, pattern: String, output: Array[String]) -> bool:
	var directory := DirAccess.open(directory_path)
	if directory == null:
		return false
	var prior_file_count := output.size()
	for file_name: String in directory.get_files():
		if file_name.match(pattern):
			output.append(directory_path.path_join(file_name))
	return output.size() > prior_file_count

func _collect_json_authored_strings(value: Variant, output: Array[String]) -> void:
	if value is Dictionary:
		for key: Variant in value.keys():
			if str(key) == "provenance":
				continue
			var field_value: Variant = value[key]
			if _is_chapter_bound_field(str(key)) and (typeof(field_value) == TYPE_INT or typeof(field_value) == TYPE_FLOAT):
				var chapter_number := int(field_value)
				if (typeof(field_value) == TYPE_FLOAT and not is_equal_approx(float(field_value), roundf(float(field_value)))) or chapter_number < 1 or chapter_number > 99:
					output.append("CH0100")
				else:
					output.append("CH%04d" % chapter_number)
			else:
				_collect_json_authored_strings(field_value, output)
	elif value is Array:
		for entry: Variant in value:
			_collect_json_authored_strings(entry, output)
	elif typeof(value) == TYPE_STRING:
		output.append(str(value))

func _is_chapter_bound_field(field_name: String) -> bool:
	return field_name in [
		"available_at", "current_chapter", "first_available_chapter", "last_available_chapter",
		"from_chapter", "through_chapter", "to_chapter", "available_from_chapter", "available_through_chapter"
	]

func _numeric_chapter_gates(source_text: String, extension: String) -> Array[int]:
	var expression := "(?i)[\"']?(?:available_at|current_chapter|first_available_chapter|last_available_chapter|from_chapter|through_chapter|to_chapter|available_from_chapter|available_through_chapter)[\"']?\\s*(?:==|!=|<=|>=|=|:|<|>)\\s*([0-9]{1,4})"
	if extension == "dialogue":
		expression = "(?i)current_chapter\\s*(?:==|!=|<=|>=|<|>)\\s*([0-9]{1,4})"
	var gate_regex := RegEx.new()
	if gate_regex.compile(expression) != OK:
		return []
	var chapter_numbers: Array[int] = []
	for gate_match: RegExMatch in gate_regex.search_all(source_text):
		chapter_numbers.append(int(gate_match.get_string(1)))
	return chapter_numbers

func _chapter_references_are_within_frozen_scope(source_text: String, require_reference: bool) -> bool:
	var references := _chapter_references(source_text)
	if require_reference and references.is_empty():
		return false
	return _chapter_numbers_are_within_frozen_scope(references)

func _chapter_numbers_are_within_frozen_scope(references: Array[int]) -> bool:
	for chapter_number: int in references:
		if chapter_number < 1 or chapter_number > 99:
			return false
	return true

func _chapter_references(source_text: String) -> Array[int]:
	var chapter_regex := RegEx.new()
	if chapter_regex.compile("(?i)(?<![0-9])CH([0-9]{4})(?![0-9])(?:\\s*[-–—]\\s*(?:CH)?([0-9]{4})(?![0-9]))?") != OK:
		return []
	var chapter_numbers: Array[int] = []
	for chapter_match: RegExMatch in chapter_regex.search_all(source_text):
		chapter_numbers.append(int(chapter_match.get_string(1)))
		if not chapter_match.get_string(2).is_empty():
			chapter_numbers.append(int(chapter_match.get_string(2)))
	var malformed_chapter_regex := RegEx.new()
	if malformed_chapter_regex.compile("(?i)(?<![0-9])CH[0-9]{5,}(?![0-9])") == OK and malformed_chapter_regex.search(source_text) != null:
		chapter_numbers.append(100)
	var malformed_range_endpoint_regex := RegEx.new()
	if malformed_range_endpoint_regex.compile("(?i)(?<![0-9])CH[0-9]{4}\\s*[-–—]\\s*(?:CH)?[0-9]{5,}(?![0-9])") == OK and malformed_range_endpoint_regex.search(source_text) != null:
		chapter_numbers.append(100)
	return chapter_numbers

func _load_level(scene_path: String) -> FRMWorldLevel:
	var current := get_tree().root.get_node_or_null("Level")
	if current != null:
		current.queue_free()
		await _wait_frames(5)
	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_error("FRM exploration test could not load scene: " + scene_path)
		return null
	var level := packed.instantiate() as FRMWorldLevel
	if level == null:
		return null
	# Match the Integrator's shared-base child order: exploration enters before the
	# FRMWorldLevel root builds its native target list, then mounts deferred.
	level.add_child(EXPLORATION_SCENE.instantiate())
	get_tree().root.add_child(level)
	await _wait_frames(8)
	await level.init_scene()
	await _wait_frames(3)
	return level

func _check_training_hud_layout(level: FRMWorldLevel) -> void:
	var viewport := get_viewport()
	var previous_size: Vector2i = viewport.size
	viewport.size = Vector2i(640, 360)
	await _wait_frames(3)
	_check_formula_progress_hud_scope(level)
	var exploration_map := level.get_node_or_null("FRMExplorationMap") as FRMExplorationMap
	var exploration_was_processing := exploration_map.is_processing() if exploration_map != null else false
	if exploration_map != null:
		exploration_map.set_process(false)
	var status_panel := level.find_child("FRMWorldStatusPanel", true, false) as Control
	var controls_panel := level.find_child("FRMWorldControlsPanel", true, false) as Control
	var controls_hint := level.find_child("FRMControlsHint", true, false) as Label
	var player_ui := level.find_child("FRMPlayerRpgUi", true, false) as CanvasLayer
	var interaction_panel := level.find_child("InteractionPanel", true, false) as Control
	var message_panel := level.find_child("FRMWorldMessagePanel", true, false) as Control
	var navigation_panel := level.find_child("NavigationHint", true, false) as Control
	if navigation_panel != null:
		navigation_panel.position = Vector2(408.0, 187.0)
		navigation_panel.size = Vector2(232.0, 60.0)
		navigation_panel.show()
	var status_rect := status_panel.get_global_rect() if status_panel != null else Rect2()
	var controls_rect := controls_panel.get_global_rect() if controls_panel != null else Rect2()
	check("640x360 FRM top panels reserve the 176px centered training-card lane",
		status_panel != null and controls_panel != null
		and status_rect.position.x >= 0.0 and status_rect.end.x <= 640.0
		and controls_rect.position.x >= 0.0 and controls_rect.end.x <= 640.0
		and controls_rect.position.x - status_rect.end.x >= 176.0)
	check("FRM help remains in the compact journey menu while duplicate rows stay hidden",
		controls_hint != null and not controls_hint.visible
		and player_ui != null and interaction_panel != null
		and interaction_panel.size.y <= 72.0
		and not player_ui.find_child("ControlsHint", true, false).visible
		and not player_ui.find_child("TechniqueFeedback", true, false).visible
		and not player_ui.find_child("QuickActions", true, false).visible
		and not player_ui.find_child("QuickHelpButton", true, false).is_visible_in_tree()
		and player_ui.find_child("ValleyMenuButton", true, false).visible
		and "操作说明" in player_ui.find_child("ValleyMenuButton", true, false).tooltip_text)
	if level.has_method("_show_message"):
		level.call("_show_message", "正午前，韩立和张铁没能到达山顶；仍因毅力被留下作记名弟子。随后莫大夫选中两人，带往神手谷。")
		await _wait_frames(2)
	var interaction_rect := interaction_panel.get_global_rect() if interaction_panel != null else Rect2()
	var message_rect := message_panel.get_global_rect() if message_panel != null else Rect2()
	var navigation_rect := navigation_panel.get_global_rect() if navigation_panel != null else Rect2()
	var message_label := level.get("message_label") as Label
	check("world feedback stays narrow, readable, and above the bottom interaction strip",
		message_panel != null and message_panel.visible and navigation_panel != null and navigation_panel.visible
		and message_rect.size.x <= 560.0 and message_rect.size.y >= 40.0 and message_rect.size.y <= 60.0
		and message_rect.position.x >= 0.0 and message_rect.end.x <= 640.0
		and message_rect.end.y <= interaction_rect.position.y + 1.0
		and message_label != null and message_label.get_line_count() <= 3
		and not message_rect.intersects(navigation_rect))
	level.set("message_time", 0.01)
	level.call("_process", 0.02)
	await _wait_frames(2)
	message_label = level.get("message_label") as Label
	check("expired world feedback clears and releases the battlefield",
		message_panel != null and not message_panel.visible
		and message_label != null and message_label.text.is_empty())
	viewport.size = previous_size
	if exploration_map != null:
		exploration_map.set_process(exploration_was_processing)
	await _wait_frames(1)

func _check_formula_progress_hud_scope(level: FRMWorldLevel) -> void:
	var campaign := level.get_node_or_null("FRMCampaignState")
	var feedback := level.get_node_or_null("FormulaPracticeFeedback")
	var panel: Control = null
	if feedback != null:
		panel = feedback.get("_panel") as Control
	check("formula progress HUD fixture exists in the valley scene", campaign != null and feedback != null and panel != null)
	if campaign == null or feedback == null or panel == null:
		return
	var original_chapter := str(campaign.get("chapter_id"))
	var original_sessions := int(campaign.get("formula_sessions"))
	var original_instruction := bool(campaign.call("has_flag", "frm_formula_instruction"))
	var original_exam_passed := bool(campaign.call("has_flag", "frm_formula_exam_passed"))
	var original_four_years_later := bool(campaign.call("has_flag", "frm_four_years_later"))
	campaign.set("formula_sessions", 4)
	campaign.call("set_chapter", "frm_seven_mystic_gate")
	campaign.call("set_flag", "frm_formula_instruction", true)
	campaign.call("set_flag", "frm_formula_exam_passed", true)
	campaign.call("set_flag", "frm_four_years_later", false)
	level.emit_signal("objective_changed", "test early formula HUD")
	check("completed formula exam remains visible during its early chapter", panel.visible)
	campaign.call("set_chapter", "u3_frm_gc_four_year_return")
	campaign.call("set_flag", "frm_four_years_later", true)
	level.emit_signal("objective_changed", "test later formula HUD")
	check("early formula progress HUD hides after the four-year time jump", not panel.visible)
	campaign.set("formula_sessions", original_sessions)
	campaign.call("set_chapter", original_chapter)
	campaign.call("set_flag", "frm_formula_instruction", original_instruction)
	campaign.call("set_flag", "frm_formula_exam_passed", original_exam_passed)
	campaign.call("set_flag", "frm_four_years_later", original_four_years_later)
	level.emit_signal("objective_changed", "restore formula HUD fixture")

func _mount_component(level: FRMWorldLevel) -> FRMExplorationMap:
	if level == null:
		return null
	var existing := level.get_node_or_null("FRMExplorationMap") as FRMExplorationMap
	var exploration := existing
	if exploration == null:
		exploration = EXPLORATION_SCENE.instantiate() as FRMExplorationMap
		level.add_child(exploration)
	await _wait_frames(3)
	if exploration != null and not exploration.discovery_requested.is_connected(_on_discovery_requested.bind(exploration)):
		exploration.discovery_requested.connect(_on_discovery_requested.bind(exploration))
	if exploration != null:
		exploration.set_discovered_ids(host_facts.get(level.map_id, []))
		await _wait_frames(1)
	return exploration

func _on_discovery_requested(request_map_id: String, discovery_id: String, exploration: FRMExplorationMap) -> void:
	var accepted_ids: Array = host_facts.get(request_map_id, [])
	if not accepted_ids.has(discovery_id):
		accepted_ids.append(discovery_id)
	host_facts[request_map_id] = accepted_ids
	exploration.resolve_discovery_request(request_map_id, discovery_id, true)

func _check_obstacles(exploration: FRMExplorationMap) -> bool:
	var rects := exploration.get_collision_rects()
	var bodies := exploration.get_obstacle_bodies()
	if rects.is_empty() or rects.size() != bodies.size():
		return false
	var player: PlayerEntity = Globals.get_player(1)
	if player == null or (player.collision_mask & 1) == 0:
		return false
	for index in range(rects.size()):
		var body := bodies[index]
		var shape_node := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if body.collision_layer != 1 or body.collision_mask != 0 or shape_node == null or not shape_node.shape is RectangleShape2D:
			print("FRM_EXPLORATION_OBSTACLE_CONFIG ", body.name, " layer=", body.collision_layer, " mask=", body.collision_mask, " shape=", shape_node)
			return false
		var shape := shape_node.shape as RectangleShape2D
		var collision_rect := Rect2(body.position - shape.size * 0.5, shape.size)
		if collision_rect.position.distance_to(rects[index].position) > 0.1 or collision_rect.size.distance_to(rects[index].size) > 0.1:
			print("FRM_EXPLORATION_OBSTACLE_RECT ", body.name, " expected=", rects[index], " actual=", collision_rect)
			return false
		var query_shape := CircleShape2D.new()
		query_shape.radius = 2.0
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = query_shape
		query.transform = Transform2D(0.0, body.global_position)
		query.collision_mask = 1
		var hits := body.get_world_2d().direct_space_state.intersect_shape(query, 12)
		var hit_body := false
		for hit: Dictionary in hits:
			if hit.get("collider") == body:
				hit_body = true
		if not hit_body:
			print("FRM_EXPLORATION_OBSTACLE_QUERY_MISS ", body.name, " origin=", body.global_position, " hits=", hits)
			return false
	# Probe across every visibly colliding terrain feature with the real player shape.
	for rect: Rect2 in rects:
		var probe_transform := player.global_transform
		probe_transform.origin = exploration.to_global(Vector2(rect.position.x - 26.0, rect.get_center().y))
		if not player.test_move(probe_transform, Vector2(rect.size.x + 52.0, 0.0)):
			print("FRM_EXPLORATION_PLAYER_COLLISION_MISS ", exploration.map_id, " ", rect)
			return false
	return true

func _check_world_bounds_alignment(level: FRMWorldLevel) -> bool:
	var expected := Rect2(Vector2.ZERO, Vector2(1024.0, 576.0))
	var bounds := FRMWorldGeometry.PLAYABLE_BOUNDS
	if bounds != expected or level.WORLD_BOUNDS != bounds or FRMExplorationMap.MAP_BOUNDS != bounds or FRMMapArt.PLAYABLE_BOUNDS != bounds:
		print("FRM_WORLD_BOUNDS_CONSTANT_MISMATCH ", level.map_id, " expected=", expected, " shared=", bounds, " level=", level.WORLD_BOUNDS, " exploration=", FRMExplorationMap.MAP_BOUNDS, " art=", FRMMapArt.PLAYABLE_BOUNDS)
		return false
	var camera := level.get_node_or_null("GameCamera2D") as Camera2D
	if camera == null or Vector4i(camera.limit_left, camera.limit_top, camera.limit_right, camera.limit_bottom) != Vector4i(0, 0, 1024, 576):
		print("FRM_WORLD_BOUNDS_CAMERA_MISMATCH ", level.map_id, " camera=", camera)
		return false
	var half_wall := FRMWorldGeometry.BOUNDARY_THICKNESS * 0.5
	var expected_walls := {
		"WorldBoundaryLeft": {"center": Vector2(bounds.position.x - half_wall, bounds.get_center().y), "size": Vector2(FRMWorldGeometry.BOUNDARY_THICKNESS, bounds.size.y + FRMWorldGeometry.VERTICAL_BOUNDARY_OVERHANG)},
		"WorldBoundaryRight": {"center": Vector2(bounds.end.x + half_wall, bounds.get_center().y), "size": Vector2(FRMWorldGeometry.BOUNDARY_THICKNESS, bounds.size.y + FRMWorldGeometry.VERTICAL_BOUNDARY_OVERHANG)},
		"WorldBoundaryTop": {"center": Vector2(bounds.get_center().x, bounds.position.y - half_wall), "size": Vector2(bounds.size.x + FRMWorldGeometry.HORIZONTAL_BOUNDARY_OVERHANG, FRMWorldGeometry.BOUNDARY_THICKNESS)},
		"WorldBoundaryBottom": {"center": Vector2(bounds.get_center().x, bounds.end.y + half_wall), "size": Vector2(bounds.size.x + FRMWorldGeometry.HORIZONTAL_BOUNDARY_OVERHANG, FRMWorldGeometry.BOUNDARY_THICKNESS)}
	}
	for wall_name: String in expected_walls:
		var wall := level.get_node_or_null(wall_name) as StaticBody2D
		var shape_node := wall.get_node_or_null("CollisionShape2D") as CollisionShape2D if wall != null else null
		if wall == null or wall.collision_layer != 1 or wall.collision_mask != 0 or shape_node == null or not shape_node.shape is RectangleShape2D:
			print("FRM_WORLD_BOUNDARY_NODE_MISMATCH ", level.map_id, " ", wall_name, " wall=", wall, " shape=", shape_node)
			return false
		var shape := shape_node.shape as RectangleShape2D
		var expected_wall: Dictionary = expected_walls[wall_name]
		if wall.position.distance_to(expected_wall.center) > 0.1 or shape.size.distance_to(expected_wall.size) > 0.1:
			print("FRM_WORLD_BOUNDARY_SHAPE_MISMATCH ", level.map_id, " ", wall_name, " center=", wall.position, " expected=", expected_wall.center, " size=", shape.size, " expected_size=", expected_wall.size)
			return false
	return true

func _check_player_world_edges(level: FRMWorldLevel) -> bool:
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		return false
	var bounds := FRMWorldGeometry.PLAYABLE_BOUNDS
	var probes := [
		{"point": Vector2(bounds.position.x + 24.0, 80.0), "outside": Vector2.LEFT},
		{"point": Vector2(bounds.end.x - 24.0, 80.0), "outside": Vector2.RIGHT},
		{"point": Vector2(80.0, bounds.position.y + 24.0), "outside": Vector2.UP},
		{"point": Vector2(80.0, bounds.end.y - 24.0), "outside": Vector2.DOWN}
	]
	var original_transform := player.global_transform
	var original_velocity := player.velocity
	for probe: Dictionary in probes:
		var transform := original_transform
		transform.origin = level.to_global(probe.point)
		if not player.test_move(transform, probe.outside * 80.0) or player.test_move(transform, -probe.outside * 2.0):
			player.global_transform = original_transform
			player.velocity = original_velocity
			return false
	player.global_transform = original_transform
	player.velocity = original_velocity
	return true

func _check_map_zoom_and_navigation(level: FRMWorldLevel, exploration: FRMExplorationMap) -> bool:
	var camera := level.get_node_or_null("GameCamera2D") as Camera2D
	if camera == null or exploration == null or level.controls_hint_label == null or level.targets.is_empty() or not InputMap.has_action("map_zoom_in") or not InputMap.has_action("map_zoom_out"):
		print("FRM_MAP_ZOOM_SETUP_MISMATCH camera=", camera, " exploration=", exploration, " targets=", level.targets.size(), " in=", InputMap.has_action("map_zoom_in"), " out=", InputMap.has_action("map_zoom_out"))
		return false
	if not level.controls_hint_label.text.contains(level._input_action_binding("map_zoom_in")) or not level.controls_hint_label.text.contains(level._input_action_binding("map_zoom_out")):
		print("FRM_MAP_ZOOM_HINT_MISMATCH ", level.controls_hint_label.text, " in=", level._input_action_binding("map_zoom_in"), " out=", level._input_action_binding("map_zoom_out"))
		return false
	var original_zoom := camera.zoom
	var zoom_in := InputEventKey.new()
	zoom_in.physical_keycode = KEY_BRACKETRIGHT
	zoom_in.pressed = true
	level._input(zoom_in)
	if not is_equal_approx(camera.zoom.x, 1.1) or not is_equal_approx(camera.zoom.y, 1.1):
		print("FRM_MAP_ZOOM_INPUT_MISMATCH ", camera.zoom)
		camera.zoom = original_zoom
		return false
	for _step in range(8):
		level._input(zoom_in)
	if not is_equal_approx(camera.zoom.x, FRMWorldLevel.MAP_ZOOM_MAX):
		print("FRM_MAP_ZOOM_MAX_MISMATCH ", camera.zoom)
		camera.zoom = original_zoom
		return false
	var zoom_out := InputEventKey.new()
	zoom_out.physical_keycode = KEY_BRACKETLEFT
	zoom_out.pressed = true
	for _step in range(12):
		level._input(zoom_out)
	if not is_equal_approx(camera.zoom.x, FRMWorldLevel.MAP_ZOOM_MIN):
		print("FRM_MAP_ZOOM_MIN_MISMATCH ", camera.zoom)
		camera.zoom = original_zoom
		return false
	var all_targets_readable := true
	var player := Globals.get_player(1) as PlayerEntity
	if player == null:
		print("FRM_MAP_ZOOM_NO_PLAYER")
		camera.zoom = original_zoom
		return false
	for zoom_value: float in [FRMWorldLevel.MAP_ZOOM_MIN, 1.0, FRMWorldLevel.MAP_ZOOM_MAX]:
		camera.zoom = Vector2.ONE * zoom_value
		await _wait_frames(2)
		exploration._update_navigation_hint()
		var player_screen: Vector2 = get_viewport().get_canvas_transform() * player.global_position
		var target := exploration._nearest_navigation_target(player.global_position)
		if target.is_empty():
			print("FRM_MAP_ZOOM_NO_TARGET zoom=", zoom_value, " map=", exploration.map_id, " targets=", level.targets)
			all_targets_readable = false
			continue
		var target_screen: Vector2 = get_viewport().get_canvas_transform() * target.position
		var visible_area := exploration._navigation_visible_area(get_viewport().get_visible_rect().size)
		var should_show_edge_hint := not visible_area.has_point(target_screen)
		var center := exploration._navigation_panel.position + exploration._navigation_panel.size * 0.5
		var center_bounds := exploration._navigation_panel_center_bounds(get_viewport().get_visible_rect().size, exploration._navigation_panel.size)
		var within_safe_area := center.x >= center_bounds.position.x and center.x <= center_bounds.end.x and center.y >= center_bounds.position.y and center.y <= center_bounds.end.y
		var direction_matches := exploration._navigation_direction.text == exploration._direction_arrow(target_screen - player_screen)
		var case_passed := exploration._navigation_panel.visible == should_show_edge_hint and (not should_show_edge_hint or (within_safe_area and direction_matches))
		if not case_passed:
			print("FRM_MAP_ZOOM_NAVIGATION_MISMATCH zoom=", camera.zoom.x, " target=", target.get("id", ""), " screen=", target_screen, " hint=", exploration._navigation_panel.visible, " expected=", should_show_edge_hint, " center=", center, " safe=", center_bounds, " arrow=", exploration._navigation_direction.text)
		all_targets_readable = all_targets_readable and case_passed
	# HUD coordinates are logical viewport coordinates; emulate 16:9 window sizes
	# through the layout math without changing the fixed 640x360 render viewport.
	for resolution: Vector2i in [Vector2i(480, 270), Vector2i(640, 360), Vector2i(1280, 720)]:
		var screen_size := Vector2(resolution)
		var safe_area := exploration._navigation_visible_area(screen_size)
		var panel_size := exploration._navigation_panel.size
		var panel_center_bounds := exploration._navigation_panel_center_bounds(screen_size, panel_size)
		for offscreen_target: Vector2 in [Vector2(-20.0, screen_size.y * 0.5), Vector2(screen_size.x + 20.0, screen_size.y * 0.5), Vector2(screen_size.x * 0.5, -20.0), Vector2(screen_size.x * 0.5, screen_size.y + 20.0)]:
			var center := Vector2(clampf(offscreen_target.x, panel_center_bounds.position.x, panel_center_bounds.end.x), clampf(offscreen_target.y, panel_center_bounds.position.y, panel_center_bounds.end.y))
			var panel_rect := Rect2(center - panel_size * 0.5, panel_size)
			if not safe_area.encloses(panel_rect):
				print("FRM_MAP_ZOOM_RESOLUTION_MISMATCH resolution=", resolution, " safe=", safe_area, " panel=", panel_rect, " center_bounds=", panel_center_bounds)
				all_targets_readable = false
	all_targets_readable = all_targets_readable and await _check_obstacle_occlusion_guidance(level, exploration, player, camera)
	camera.zoom = original_zoom
	await _wait_frames(2)
	exploration._update_navigation_hint()
	return all_targets_readable

func _check_obstacle_occlusion_guidance(level: FRMWorldLevel, exploration: FRMExplorationMap, player: PlayerEntity, camera: Camera2D) -> bool:
	if level.targets.is_empty() or exploration.get_collision_rects().is_empty():
		return false
	var target_position: Vector2 = level.targets[0].get("position", Vector2.ZERO)
	var player_position := player.global_position
	var original_zoom := camera.zoom
	var selected_obstacle := Rect2()
	var start := Vector2.ZERO
	var finish := Vector2.ZERO
	camera.zoom = Vector2.ONE * FRMWorldLevel.MAP_ZOOM_MAX
	for obstacle: Rect2 in exploration.get_collision_rects():
		var center := obstacle.get_center()
		var candidate_start := center - Vector2(0.0, 70.0)
		var candidate_finish := center + Vector2(0.0, 70.0)
		if not FRMWorldGeometry.PLAYABLE_BOUNDS.has_point(candidate_start) or not FRMWorldGeometry.PLAYABLE_BOUNDS.has_point(candidate_finish):
			continue
		player.global_position = level.to_global(candidate_start)
		level.targets[0]["position"] = candidate_finish
		level.map_art.set_landmarks(level._landmark_data())
		await _wait_frames(4)
		var screen_position: Vector2 = get_viewport().get_canvas_transform() * level.to_global(candidate_finish)
		if exploration._navigation_visible_area(get_viewport().get_visible_rect().size).has_point(screen_position):
			selected_obstacle = obstacle
			start = level.to_global(candidate_start)
			finish = level.to_global(candidate_finish)
			break
	level.targets[0]["position"] = target_position
	level.map_art.set_landmarks(level._landmark_data())
	if selected_obstacle.size == Vector2.ZERO:
		print("FRM_MAP_ZOOM_NO_VISIBLE_OCCLUSION_FIXTURE blockers=", exploration.get_collision_rects())
		player.global_position = player_position
		camera.zoom = original_zoom
		return false
	var obscured := exploration._navigation_target_is_obscured(start, finish)
	exploration._update_navigation_hint()
	var target_screen: Vector2 = get_viewport().get_canvas_transform() * finish
	var target_in_view := exploration._navigation_visible_area(get_viewport().get_visible_rect().size).has_point(target_screen)
	var hint_visible := exploration._navigation_panel.visible
	player.global_position = player_position
	camera.zoom = original_zoom
	await _wait_frames(2)
	exploration._update_navigation_hint()
	if not (obscured and target_in_view and hint_visible):
		print("FRM_MAP_ZOOM_OCCLUSION_MISMATCH blocker=", selected_obstacle, " start=", start, " target=", finish, " obscured=", obscured, " target_in_view=", target_in_view, " hint=", hint_visible)
	return obscured and target_in_view and hint_visible

func _check_route_traversal(exploration: FRMExplorationMap) -> bool:
	var player: PlayerEntity = Globals.get_player(1)
	if player == null:
		return false
	for route: PackedVector2Array in exploration.get_route_paths():
		for index in range(route.size() - 1):
			var start := route[index]
			var finish := route[index + 1]
			var delta := finish - start
			var distance := delta.length()
			var steps := maxi(1, ceili(distance / 20.0))
			for step in range(steps):
				var segment_start := start.lerp(finish, float(step) / float(steps))
				var segment_end := start.lerp(finish, float(step + 1) / float(steps))
				var probe_transform := player.global_transform
				probe_transform.origin = exploration.to_global(segment_start)
				if player.test_move(probe_transform, segment_end - segment_start):
					print("FRM_EXPLORATION_ROUTE_BLOCKED ", exploration.map_id, " route=", route, " at=", segment_start)
					return false
	return true

func _character_targets(level: FRMWorldLevel) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for target: Dictionary in level.targets:
		if not level._character_dialogue_spec(target).is_empty():
			result.append(target)
	return result

func _check_npc_route_clearance(level: FRMWorldLevel, exploration: FRMExplorationMap, character_targets: Array[Dictionary]) -> bool:
	var player := Globals.get_player(1) as PlayerEntity
	var player_shape_node := player.get_node_or_null("CollisionShape2D") as CollisionShape2D if player != null else null
	var npc_scene := load("res://scenes/characters/frm_world_npc.tscn") as PackedScene
	var npc := npc_scene.instantiate() as FRMNPCPresenceActor if npc_scene != null else null
	var npc_shape_node := npc.get_node_or_null("CollisionShape2D") as CollisionShape2D if npc != null else null
	if player_shape_node == null or not player_shape_node.shape is CapsuleShape2D or npc_shape_node == null or not npc_shape_node.shape is CircleShape2D:
		if npc != null:
			npc.free()
		return false
	var player_shape := player_shape_node.shape as CapsuleShape2D
	var npc_shape := npc_shape_node.shape as CircleShape2D
	var minimum_clearance := player_shape.radius + npc_shape.radius + (npc_shape_node.position - player_shape_node.position).length() + 1.0
	var routes := exploration.get_route_paths()
	if routes.size() != 2:
		npc.free()
		return false
	level.entities.add_child(npc)
	await _wait_frames(2)
	for target: Dictionary in character_targets:
		var actor_center_in_player_space: Vector2 = target.position + npc_shape_node.position - player_shape_node.position
		for route: PackedVector2Array in routes:
			var route_distance := exploration._distance_to_route(actor_center_in_player_space, route)
			if route_distance < minimum_clearance:
				print("FRM_NPC_ROUTE_CLEARANCE_MISMATCH map=", level.map_id, " target=", target.get("id", ""), " distance=", route_distance, " required=", minimum_clearance)
				npc.queue_free()
				return false
		npc.position = target.position
		npc._set_present(true)
		await _wait_frames(1)
		if not _check_route_traversal(exploration):
			print("FRM_NPC_PHYSICS_ROUTE_BLOCKED map=", level.map_id, " target=", target.get("id", ""))
			npc.queue_free()
			return false
		npc._set_present(false)
	npc.queue_free()
	await _wait_frames(2)
	return true

func _check_practice_spawn_clearance(level: FRMWorldLevel, exploration: FRMExplorationMap) -> bool:
	var player := Globals.get_player(1) as PlayerEntity
	var player_shape_node := player.get_node_or_null("CollisionShape2D") as CollisionShape2D if player != null else null
	var encounter_scene := load("res://entities/enemies/g08/g08_optional_practice_encounter.tscn") as PackedScene
	var encounter := encounter_scene.instantiate() as G08PracticeEncounter if encounter_scene != null else null
	if encounter == null:
		return false
	if player == null or player_shape_node == null or player_shape_node.shape == null or player_shape_node.disabled:
		encounter.free()
		return false
	var spawn_origin := FRMWorldLevel.G08_OPTIONAL_PRACTICE_POSITION
	var routes := exploration.get_route_paths()
	if routes.size() != 2:
		encounter.free()
		return false
	if encounter.enemies.size() != 2:
		print("FRM_PRACTICE_SPAWN_ENEMY_COUNT_MISMATCH expected=2 actual=", encounter.enemies.size())
		encounter.free()
		return false
	for enemy: Node2D in encounter.enemies:
		if enemy == null or not is_instance_valid(enemy):
			print("FRM_PRACTICE_SPAWN_ENEMY_MISSING")
			encounter.free()
			return false
		var enemy_shape_node := enemy.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if enemy_shape_node == null or enemy_shape_node.shape == null or enemy_shape_node.disabled:
			print("FRM_PRACTICE_SPAWN_SHAPE_MISSING enemy=", enemy)
			encounter.free()
			return false
		# Stop the actors while retaining their real collision bodies. The route
		# sweep below then checks the authored player shape against the actual
		# enemy shapes instead of approximating capsules with summed radii.
		enemy.stop()
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	level.entities.add_child(encounter)
	encounter.position = spawn_origin
	await _wait_frames(2)
	var routes_are_clear := _check_route_traversal(exploration)
	if not routes_are_clear:
		print("FRM_PRACTICE_PHYSICS_ROUTE_BLOCKED spawn=", spawn_origin, " routes=", routes)
	encounter.queue_free()
	await _wait_frames(2)
	return routes_are_clear

func _route_labels_are_distinct(labels: Array[Dictionary]) -> bool:
	if labels.size() != 2:
		return false
	var found_primary := false
	var found_alternate := false
	for cue: Dictionary in labels:
		var label := str(cue.get("label", ""))
		found_primary = found_primary or label.begins_with("A · ")
		found_alternate = found_alternate or label.begins_with("B · ")
	return found_primary and found_alternate

func _route_labels_track_their_routes(exploration: FRMExplorationMap) -> bool:
	var labels := exploration.get_route_labels()
	var routes := exploration.get_route_paths()
	if labels.size() != 2 or routes.size() != 2:
		return false
	for cue: Dictionary in labels:
		var label := str(cue.get("label", ""))
		var route_index := 0 if label.begins_with("A · ") else 1 if label.begins_with("B · ") else -1
		if route_index < 0:
			return false
		var distance := exploration._distance_to_route(cue.get("position", Vector2.ZERO), routes[route_index])
		if distance > 48.0:
			print("FRM_ROUTE_LABEL_DISTANCE_MISMATCH map=", exploration.map_id, " route=", label, " distance=", distance)
			return false
	return true

func _route_labels_leave_interactions_clear(level: FRMWorldLevel, exploration: FRMExplorationMap) -> bool:
	for cue: Dictionary in exploration.get_route_labels():
		var point: Vector2 = cue.get("position", Vector2.ZERO)
		var label := str(cue.get("label", ""))
		var label_size := ThemeDB.fallback_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
		var route_badge := Rect2(point, Vector2(label_size.x + 18.0, 22.0))
		for target: Dictionary in level.targets:
			var target_point: Vector2 = target.get("position", Vector2.ZERO)
			var target_marker := Rect2(target_point - Vector2(12.0, 12.0), Vector2(24.0, 24.0))
			var target_label_width := ThemeDB.fallback_font.get_string_size(str(target.get("label", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			var target_label := Rect2(target_point + Vector2(14.0, -10.0), Vector2(target_label_width, 14.0))
			if route_badge.intersects(target_marker) or route_badge.intersects(target_label):
				print("FRM_ROUTE_LABEL_INTERACTION_OVERLAP map=", level.map_id, " route=", label, " target=", target.get("id", ""))
				return false
		for discovery_id: String in exploration.get_discovery_ids():
			var discovery_point := exploration.get_discovery_position(discovery_id)
			var discovery_marker := Rect2(discovery_point - Vector2(12.0, 12.0), Vector2(24.0, 24.0))
			var discovery_label := Rect2(discovery_point + Vector2(13.0, -9.0), Vector2(160.0, 14.0))
			if route_badge.intersects(discovery_marker) or route_badge.intersects(discovery_label):
				print("FRM_ROUTE_LABEL_DISCOVERY_OVERLAP map=", level.map_id, " route=", label, " discovery=", discovery_id)
				return false
	return true

func _transfer_is(level: FRMWorldLevel, route_node: String, scene_path: String, destination: String) -> bool:
	var transfer := level.transfers.get_node_or_null(route_node) as Transfer
	return transfer != null and transfer.level_path == scene_path and transfer.destination_name == destination

func _travel(level: FRMWorldLevel, route_id: String, expected_map_id: String) -> bool:
	if level == null or not await _interact(level, route_id):
		return false
	for _frame in range(480):
		await get_tree().process_frame
		var current := Globals.get_current_level() as FRMWorldLevel
		if current != null and current.map_id == expected_map_id and not SceneManager._loading_in_progress:
			await _wait_frames(3)
			return current.get_path() == NodePath("/root/Level")
	return false

func _interact(level: FRMWorldLevel, target_id: String) -> bool:
	if level == null:
		return false
	var target: Dictionary = level._target_by_id(target_id)
	var player: PlayerEntity = Globals.get_player(1)
	if target.is_empty() or player == null:
		return false
	player.global_position = level.to_global(target.position)
	player.velocity = Vector2.ZERO
	await get_tree().physics_frame
	if _cold_route_probe_armed and target_id == "return_to_shenshou_valley":
		_cold_route_probe_cache_before_request = ResourceLoader.has_cached("res://scenes/levels/frm_shenshou_valley.tscn")
		_cold_route_probe_request_started_usec = Time.get_ticks_usec()
	return level.interact_target(target_id)

func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await get_tree().physics_frame

func _record_transfer_start() -> void:
	_transfer_start_events += 1

func _record_transfer_complete() -> void:
	_transfer_complete_events += 1

func _record_scene_load_failure(content_path: String, reason: String) -> void:
	_scene_load_failure_events.append({"path": content_path, "reason": reason})

func _record_scene_transition_start(_loading_screen) -> void:
	_scene_transition_started_msec = Time.get_ticks_msec() if _runtime_window_active or _cold_route_probe_armed else -1
	if _cold_route_probe_armed:
		_cold_route_probe_load_started_usec = Time.get_ticks_usec()
		_cold_route_probe_cache_at_load_start = ResourceLoader.has_cached("res://scenes/levels/frm_shenshou_valley.tscn")
		var screen := SceneManager._loading_screen as LoadingScreen
		var midpoint_callback := Callable(self, "_record_cold_route_midpoint")
		if screen != null and not screen.transition_in_complete.is_connected(midpoint_callback):
			screen.transition_in_complete.connect(midpoint_callback, CONNECT_ONE_SHOT)
	var level := Globals.get_current_level() as FRMWorldLevel
	_scene_transition_from_map = level.map_id if level != null else "unknown"

func _record_cold_route_midpoint() -> void:
	if _cold_route_probe_armed and _cold_route_probe_midpoint_usec < 0:
		_cold_route_probe_midpoint_usec = Time.get_ticks_usec()

func _record_scene_transition_complete(loaded_scene: Node) -> void:
	if _scene_transition_started_msec < 0:
		return
	var duration_msec := Time.get_ticks_msec() - _scene_transition_started_msec
	if _runtime_window_active:
		_scene_transition_durations_msec.append(duration_msec)
	_scene_transition_started_msec = -1
	if _cold_route_probe_armed and not _cold_route_probe_complete:
		var completed_usec := Time.get_ticks_usec()
		var timing := {
			"preflight_scope": "FRM destination ResourceLoader.load/instantiate/map-build before SceneManager load_start",
			"source_map": _scene_transition_from_map,
			"destination_map": loaded_scene.map_id if loaded_scene is FRMWorldLevel else "unknown",
			"destination_cached_before_interact": _cold_route_probe_cache_before_request,
			"resource_loader_has_cached_at_scene_manager_load_start": _cold_route_probe_cache_at_load_start,
			"synchronous_route_preflight_ms": float(_cold_route_probe_load_started_usec - _cold_route_probe_request_started_usec) / 1000.0,
			"load_start_to_opaque_midpoint_ms": float(_cold_route_probe_midpoint_usec - _cold_route_probe_load_started_usec) / 1000.0,
			"opaque_midpoint_to_load_complete_ms": float(completed_usec - _cold_route_probe_midpoint_usec) / 1000.0,
			"request_to_load_complete_ms": float(completed_usec - _cold_route_probe_request_started_usec) / 1000.0
		}
		print("FRM_UNCACHED_DESTINATION_ROUTE_TIMING ", JSON.stringify(timing))
		_cold_route_probe_complete = true
	if _runtime_window_active and duration_msec >= SLOW_SCENE_TRANSITION_THRESHOLD_MS:
		var destination_map := "unknown"
		if loaded_scene is FRMWorldLevel:
			destination_map = (loaded_scene as FRMWorldLevel).map_id
		_emit_runtime_diagnostic("slow_scene_transition", {
			"from_map": _scene_transition_from_map,
			"to_map": destination_map,
			"duration_ms": duration_msec
		})

func _begin_runtime_metrics_window(started_msec: int) -> void:
	_runtime_samples.clear()
	_runtime_frame_process_ms.clear()
	_scene_transition_durations_msec.clear()
	_runtime_diagnostic_count = 0
	_runtime_started_msec = started_msec
	_runtime_window_ended_msec = 0
	_next_runtime_sample_msec = started_msec
	_last_slow_frame_diagnostic_msec = started_msec - 1000
	_scene_transition_started_msec = -1
	_runtime_window_active = _collect_runtime_metrics

func _end_runtime_metrics_window(ended_msec: int) -> void:
	_runtime_window_active = false
	_runtime_window_ended_msec = ended_msec

func _record_runtime_frame_metrics(fps: float, frame_process_seconds: float, sample_msec: int, emit_diagnostic: bool = true) -> bool:
	var frame_process_ms := frame_process_seconds * 1000.0
	_runtime_frame_process_ms.append(frame_process_ms)
	var slow_frame_reasons: Array[String] = []
	if fps > 0.0 and fps < LOW_FPS_DIAGNOSTIC_THRESHOLD:
		slow_frame_reasons.append("fps_below_threshold")
	if frame_process_ms >= SCRIPT_TIME_DIAGNOSTIC_THRESHOLD_MS:
		slow_frame_reasons.append("script_process_time_above_threshold")
	if slow_frame_reasons.is_empty() or sample_msec - _last_slow_frame_diagnostic_msec < 1000:
		return false
	_last_slow_frame_diagnostic_msec = sample_msec
	if emit_diagnostic:
		_emit_runtime_diagnostic("slow_frame_sample", {
			"reasons": slow_frame_reasons,
			"fps": fps,
			"frame_process_ms": frame_process_ms,
			"script_process_ms": frame_process_ms,
			"static_memory_bytes": int(Performance.get_monitor(Performance.MEMORY_STATIC)),
			"object_count": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
			"node_count": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
			"resource_count": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
		})
	return true

func _sample_runtime_metrics() -> void:
	var sample := {
		"elapsed_msec": Time.get_ticks_msec(),
		"fps": float(Performance.get_monitor(Performance.TIME_FPS)),
		"static_memory_bytes": int(Performance.get_monitor(Performance.MEMORY_STATIC)),
		"object_count": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"node_count": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"resource_count": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))
	}
	if not _runtime_samples.is_empty():
		var previous: Dictionary = _runtime_samples[-1]
		var memory_delta := int(sample["static_memory_bytes"]) - int(previous["static_memory_bytes"])
		var object_delta := int(sample["object_count"]) - int(previous["object_count"])
		var node_delta := int(sample["node_count"]) - int(previous["node_count"])
		var resource_delta := int(sample["resource_count"]) - int(previous["resource_count"])
		var memory_spike := memory_delta >= MEMORY_GROWTH_DIAGNOSTIC_THRESHOLD_BYTES
		var object_spike := object_delta >= OBJECT_GROWTH_DIAGNOSTIC_THRESHOLD
		var node_spike := node_delta >= NODE_GROWTH_DIAGNOSTIC_THRESHOLD
		var resource_spike := resource_delta >= RESOURCE_GROWTH_DIAGNOSTIC_THRESHOLD
		if memory_spike or object_spike or node_spike or resource_spike:
			_emit_runtime_diagnostic("resource_spike_sample", {
				"memory_delta_bytes": memory_delta,
				"object_delta": object_delta,
				"node_delta": node_delta,
				"resource_delta": resource_delta,
				"static_memory_bytes": sample["static_memory_bytes"],
				"object_count": sample["object_count"],
				"node_count": sample["node_count"],
				"resource_count": sample["resource_count"]
			})
	_runtime_samples.append(sample)

func _emit_runtime_diagnostic(event_type: String, details: Dictionary) -> void:
	var level := Globals.get_current_level() as FRMWorldLevel
	var diagnostic := {
		"type": event_type,
		"elapsed_seconds": float(Time.get_ticks_msec() - _runtime_started_msec) / 1000.0,
		"map_id": level.map_id if level != null else "unknown"
	}
	diagnostic.merge(details, true)
	_runtime_diagnostic_count += 1
	print("FRM_RUNTIME_DIAGNOSTIC ", JSON.stringify(diagnostic))

func _run_region_performance_soak() -> void:
	var started_msec := Time.get_ticks_msec()
	_begin_runtime_metrics_window(started_msec)
	var deadline_msec := started_msec + _soak_seconds * 1000
	var transition_count := 0
	while Time.get_ticks_msec() < deadline_msec:
		var level := Globals.get_current_level() as FRMWorldLevel
		if level == null:
			check("performance soak keeps a playable region loaded", false)
			break
		var going_to_peak := level.map_id == "frm_map_shenshou_valley"
		var route_id := "visit_red_water_peak" if going_to_peak else "return_to_shenshou_valley"
		var expected_map := "frm_map_red_water_peak" if going_to_peak else "frm_map_shenshou_valley"
		var start_events_before := _transfer_start_events
		var complete_events_before := _transfer_complete_events
		var transitioned := await _travel(level, route_id, expected_map)
		if not transitioned:
			check("performance soak region change completes", false)
			break
		transition_count += 1
		check("performance soak transfer emits one start/completion", _transfer_start_events == start_events_before + 1 and _transfer_complete_events == complete_events_before + 1)
	var timed_window_ended_msec := Time.get_ticks_msec()
	_end_runtime_metrics_window(timed_window_ended_msec)
	var final_level := Globals.get_current_level() as FRMWorldLevel
	if final_level != null and final_level.map_id == "frm_map_red_water_peak":
		var final_start_events_before := _transfer_start_events
		var final_complete_events_before := _transfer_complete_events
		var returned_to_valley := await _travel(final_level, "return_to_shenshou_valley", "frm_map_shenshou_valley")
		check("performance soak checks its final return to Valley", returned_to_valley)
		check("performance soak final return emits one start/completion", _transfer_start_events == final_start_events_before + 1 and _transfer_complete_events == final_complete_events_before + 1)
	final_level = Globals.get_current_level() as FRMWorldLevel
	check("performance soak ends in Valley", final_level != null and final_level.map_id == "frm_map_shenshou_valley")
	check("timed performance soak completed at least one map transition", transition_count > 0)
	print("FRM_RUNTIME_SOAK seconds_requested=", _soak_seconds, " timed_window_seconds=", float(timed_window_ended_msec - started_msec) / 1000.0, " including_final_return_seconds=", float(Time.get_ticks_msec() - started_msec) / 1000.0, " region_transitions=", transition_count)

func _emit_runtime_metrics() -> void:
	var fps_values: Array[float] = []
	var memory_values: Array[int] = []
	var object_values: Array[int] = []
	var node_values: Array[int] = []
	var resource_values: Array[int] = []
	for sample in _runtime_samples:
		fps_values.append(float(sample.get("fps", 0.0)))
		memory_values.append(int(sample.get("static_memory_bytes", 0)))
		object_values.append(int(sample.get("object_count", 0)))
		node_values.append(int(sample.get("node_count", 0)))
		resource_values.append(int(sample.get("resource_count", 0)))
	var sorted_transition_times := _scene_transition_durations_msec.duplicate()
	sorted_transition_times.sort()
	var transition_time_sum := 0
	for transition_time in _scene_transition_durations_msec:
		transition_time_sum += transition_time
	var metrics := {
		"display_server": DisplayServer.get_name(),
		"sample_count": _runtime_samples.size(),
		"frame_sample_count": _runtime_frame_process_ms.size(),
		"diagnostic_event_count": _runtime_diagnostic_count,
		"soak_seconds_requested": _soak_seconds,
		"soak_window_seconds": float(_runtime_window_ended_msec - _runtime_started_msec) / 1000.0,
		"fps_min": _min_float(fps_values),
		"fps_median": _percentile_float(fps_values, 0.5),
		"fps_p95": _percentile_float(fps_values, 0.95),
		"fps_max": _max_float(fps_values),
		"frame_process_ms_p95": _percentile_float(_runtime_frame_process_ms, 0.95),
		"static_memory_bytes_first": memory_values[0] if not memory_values.is_empty() else 0,
		"static_memory_bytes_last": memory_values[-1] if not memory_values.is_empty() else 0,
		"static_memory_bytes_peak": _max_int(memory_values),
		"objects_first": object_values[0] if not object_values.is_empty() else 0,
		"objects_last": object_values[-1] if not object_values.is_empty() else 0,
		"objects_peak": _max_int(object_values),
		"nodes_first": node_values[0] if not node_values.is_empty() else 0,
		"nodes_last": node_values[-1] if not node_values.is_empty() else 0,
		"nodes_peak": _max_int(node_values),
		"resources_first": resource_values[0] if not resource_values.is_empty() else 0,
		"resources_last": resource_values[-1] if not resource_values.is_empty() else 0,
		"scene_transition_count": sorted_transition_times.size(),
		"scene_transition_ms_min": sorted_transition_times[0] if not sorted_transition_times.is_empty() else 0,
		"scene_transition_ms_median": _percentile_int(sorted_transition_times, 0.5),
		"scene_transition_ms_p95": _percentile_int(sorted_transition_times, 0.95),
		"scene_transition_ms_max": sorted_transition_times[-1] if not sorted_transition_times.is_empty() else 0,
		"scene_transition_ms_mean": float(transition_time_sum) / sorted_transition_times.size() if not sorted_transition_times.is_empty() else 0.0
	}
	print("FRM_RUNTIME_METRICS ", JSON.stringify(metrics))

func _assert_runtime_metrics_window_contract() -> void:
	_runtime_samples.append({"fps": 60.0})
	_record_runtime_frame_metrics(60.0, 0.016, 1000, false)
	var transient_slow_frame_detected := _record_runtime_frame_metrics(60.0, 0.080, 2001, false)
	check("runtime frame recorder retains every rendered-frame sample for p95", _runtime_frame_process_ms.size() == 2 and _percentile_float(_runtime_frame_process_ms, 0.95) == 80.0)
	check("runtime frame recorder detects a transient slow frame without emitting in headless tests", transient_slow_frame_detected and _runtime_diagnostic_count == 0)
	_scene_transition_durations_msec.append(99)
	_scene_transition_started_msec = 88
	_begin_runtime_metrics_window(3000)
	check("performance soak starts with empty metric buffers and no pre-soak transition", _runtime_samples.is_empty() and _runtime_frame_process_ms.is_empty() and _scene_transition_durations_msec.is_empty() and _runtime_diagnostic_count == 0 and _scene_transition_started_msec == -1 and _runtime_started_msec == 3000)
	_end_runtime_metrics_window(4000)
	check("performance soak metric window can be stopped before final return", not _runtime_window_active and _runtime_window_ended_msec == 4000)

func _percentile_float(values: Array[float], percentile: float) -> float:
	if values.is_empty():
		return 0.0
	var ordered: Array[float] = values.duplicate()
	ordered.sort()
	return ordered[clampi(int(ceil(float(ordered.size() - 1) * percentile)), 0, ordered.size() - 1)]

func _assert_map_guidance_localization(level: FRMWorldLevel, exploration: FRMExplorationMap) -> void:
	var original_locale := TranslationServer.get_locale()
	var english_routes: Array[String] = []
	var english_hazards: Array[String] = []
	var english_discoveries: Array[String] = []
	var english_ok := true
	TranslationServer.set_locale("en")
	for _frame in range(3):
		await get_tree().process_frame
	english_ok = exploration._navigation_caption.text == "Nearest point"
	for cue: Dictionary in exploration.get_route_labels():
		var label := str(cue.get("label", ""))
		english_routes.append(label)
		english_ok = english_ok and (label.begins_with("A · ") or label.begins_with("B · ")) and not _has_cjk_copy(label)
	for cue: Dictionary in exploration.get_hazard_cues():
		var label := str(cue.get("label", ""))
		english_hazards.append(label)
		english_ok = english_ok and not label.is_empty() and not _has_cjk_copy(label)
	for target_id: String in exploration.get_discovery_target_ids():
		var target := level._target_by_id(target_id)
		var label := str(target.get("label", ""))
		english_discoveries.append(label)
		english_ok = english_ok and (label.begins_with("Search: ") or label.begins_with("Found: ")) and not _has_cjk_copy(label)
	check("English edge, route, hazard, and Host-backed discovery copy renders on " + level.map_id,
		english_ok and english_routes.size() == 2 and not english_hazards.is_empty() and english_discoveries.size() == 2
		and _route_labels_leave_interactions_clear(level, exploration))
	check("English composed discovery and caution text fits its draw width on " + level.map_id,
		_map_copy_fits_draw_width(exploration))
	# Wait out unrelated redraws, then require the actual CanvasItem draw signal
	# after a binding-only change. Calling the text formatter alone misses stale art.
	var original_events := InputMap.action_get_events("interact")
	var redraws := [0]
	var on_draw := func() -> void: redraws[0] += 1
	exploration.draw.connect(on_draw)
	for _frame in range(3):
		await get_tree().process_frame
	var before_rebind: int = redraws[0]
	InputMap.action_erase_events("interact")
	var rebound := InputEventKey.new()
	rebound.physical_keycode = KEY_Q
	InputMap.action_add_event("interact", rebound)
	for _frame in range(3):
		await get_tree().process_frame
	check("binding-only change redraws discovery artwork on " + level.map_id,
		redraws[0] > before_rebind and exploration._discovery_art_label(exploration._discoveries[0], false).begins_with("Q · "))
	exploration.draw.disconnect(on_draw)
	InputMap.action_erase_events("interact")
	for event: InputEvent in original_events:
		InputMap.action_add_event("interact", event)

	var italian_ok := true
	TranslationServer.set_locale("it")
	for _frame in range(3):
		await get_tree().process_frame
	italian_ok = exploration._navigation_caption.text == "Punto più vicino"
	var italian_routes: Array[String] = []
	for cue: Dictionary in exploration.get_route_labels():
		var label := str(cue.get("label", ""))
		italian_routes.append(label)
		italian_ok = italian_ok and not label.is_empty() and not _has_cjk_copy(label)
	for index in range(italian_routes.size()):
		italian_ok = italian_ok and index < english_routes.size() and italian_routes[index] != english_routes[index]
	var italian_hazards := exploration.get_hazard_cues()
	for index in range(italian_hazards.size()):
		var label := str(italian_hazards[index].get("label", ""))
		italian_ok = italian_ok and not label.is_empty() and not _has_cjk_copy(label)
		italian_ok = italian_ok and index < english_hazards.size() and label != english_hazards[index]
	for index in range(exploration.get_discovery_target_ids().size()):
		var target_id := exploration.get_discovery_target_ids()[index]
		var label := str(level._target_by_id(target_id).get("label", ""))
		italian_ok = italian_ok and (label.begins_with("Esplora: ") or label.begins_with("Annotato: ")) and not _has_cjk_copy(label)
		italian_ok = italian_ok and index < english_discoveries.size() and label != english_discoveries[index]
	check("Italian edge, route, hazard, and Host-backed discovery copy is translated on " + level.map_id,
		italian_ok and italian_routes.size() == 2 and italian_hazards.size() == english_hazards.size()
		and _route_labels_leave_interactions_clear(level, exploration))
	check("Italian composed discovery and caution text fits its draw width on " + level.map_id,
		_map_copy_fits_draw_width(exploration))

	TranslationServer.set_locale("zh")
	for _frame in range(3):
		await get_tree().process_frame
	var chinese_ok := exploration._navigation_caption.text == "最近地点"
	var source_routes: Array = exploration._layout.get("route_labels", [])
	var fallback_routes := exploration.get_route_labels()
	for index in range(source_routes.size()):
		chinese_ok = chinese_ok and str(fallback_routes[index].get("label", "")) == str(source_routes[index].get("label", ""))
	var source_hazards: Array = exploration._layout.get("hazards", [])
	var fallback_hazards := exploration.get_hazard_cues()
	for index in range(source_hazards.size()):
		chinese_ok = chinese_ok and str(fallback_hazards[index].get("label", "")) == str(source_hazards[index].get("label", ""))
	for target_id: String in exploration.get_discovery_target_ids():
		chinese_ok = chinese_ok and _has_cjk_copy(str(level._target_by_id(target_id).get("label", "")))
	check("Chinese source copy remains the fallback for existing map guidance on " + level.map_id,
		chinese_ok and fallback_routes.size() == 2 and fallback_hazards.size() == source_hazards.size())

	TranslationServer.set_locale(original_locale)
	for _frame in range(3):
		await get_tree().process_frame

func _map_copy_fits_draw_width(exploration: FRMExplorationMap) -> bool:
	var fits := true
	for discovery: Dictionary in exploration._layout.get("discoveries", []):
		for found in [false, true]:
			var copy := exploration._discovery_art_label(discovery, found)
			var width := ThemeDB.fallback_font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
			if width > 160.0:
				print("FRM_MAP_COPY_OVERFLOW width=", width, " copy=", copy)
				fits = false
	for cue: Dictionary in exploration.get_hazard_cues():
		var copy := exploration._localized_map_copy("FRM_EXPLORATION_CAUTION", "慎") + " · " + str(cue.label)
		var width := ThemeDB.fallback_font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		if width > 150.0:
			print("FRM_MAP_COPY_OVERFLOW width=", width, " copy=", copy)
			fits = false
	return fits

func _has_cjk_copy(copy: String) -> bool:
	for index in range(copy.length()):
		var codepoint := copy.unicode_at(index)
		if codepoint >= 0x4E00 and codepoint <= 0x9FFF:
			return true
	return false

func _percentile_int(values: Array[int], percentile: float) -> int:
	if values.is_empty():
		return 0
	return values[clampi(int(ceil(float(values.size() - 1) * percentile)), 0, values.size() - 1)]

func _min_float(values: Array[float]) -> float:
	return values.min() if not values.is_empty() else 0.0

func _max_float(values: Array[float]) -> float:
	return values.max() if not values.is_empty() else 0.0

func _max_int(values: Array[int]) -> int:
	return values.max() if not values.is_empty() else 0

func _assert_world_hud_coordinator_contract() -> void:
	var narrow_layout := WORLD_HUD_COORDINATOR.compute_panel_layout({
		"viewport_size": Vector2(320.0, 240.0),
		"status_combined_minimum": Vector2(220.0, 52.0),
		"controls_combined_minimum": Vector2(270.0, 72.0),
		"controls_minimum_width": 176.0,
		"practice_combined_minimum": Vector2(410.0, 90.0),
		"practice_settings_expanded": false,
	})
	var status_position: Vector2 = narrow_layout.status_position
	var status_size: Vector2 = narrow_layout.status_size
	var controls_position: Vector2 = narrow_layout.controls_position
	var controls_size: Vector2 = narrow_layout.controls_size
	check("HUD layout component stacks narrow panels without overlap or viewport overflow",
		controls_position.y >= status_position.y + status_size.y
		and status_position.x >= 0.0 and controls_position.x >= 0.0
		and status_position.x + status_size.x <= 320.0
		and controls_position.x + controls_size.x <= 320.0
		and controls_position.y + controls_size.y <= 240.0)
	check("practice layout keeps its measured compact width and bottom-center anchor",
		float(narrow_layout.practice_offsets.left) == -258.0
		and float(narrow_layout.practice_offsets.right) == 152.0
		and float(narrow_layout.practice_offsets.bottom) == -116.0)
	check("layout application safely rejects missing scene-owned panels",
		not WORLD_HUD_COORDINATOR.apply_panel_layout({}, narrow_layout))
	check("HUD refresh safely rejects a missing required objective control",
		not bool(WORLD_HUD_COORDINATOR.refresh_hud({}, {}).get("ok", true)))
	check("practice presentation safely rejects a missing panel",
		not WORLD_HUD_COORDINATOR.refresh_practice_panel({}, {"visible": true}))

	var objective := Label.new()
	var title := Label.new()
	var status := Label.new()
	var resources := Label.new()
	var technique_copy := Label.new()
	var eye := Button.new()
	var wind := Button.new()
	var technique_toggle := Button.new()
	var technique_row := HBoxContainer.new()
	var technique_controls := VBoxContainer.new()
	var controls_panel := PanelContainer.new()
	var hud_controls := {
		"objective_label": objective, "map_title_label": title, "status_label": status,
		"resource_label": resources, "technique_status_label": technique_copy,
		"eye_sight_button": eye, "wind_art_button": wind,
		"technique_toggle_button": technique_toggle, "technique_top_row": technique_row,
		"technique_controls": technique_controls, "controls_panel": controls_panel,
	}
	var display := {
		"objective_copy": "新目标", "map_title_copy": "韩家村", "status_copy": "生命 8/8",
		"resource_copy": "灵力 2/2", "technique_copy": "御风诀待命",
		"eye_sight_available": true, "eye_sight_active": false, "eye_sight_binding": "V",
		"wind_art_available": false, "wind_art_active": false, "wind_art_binding": "W",
		"technique_actions_required": true, "technique_input_allowed": false,
	}
	var refresh_result := WORLD_HUD_COORDINATOR.refresh_hud(hud_controls, display)
	check("explicit HUD view state updates labels and returns the objective-change output",
		bool(refresh_result.get("ok", false)) and bool(refresh_result.get("objective_changed", false))
		and objective.text == "新目标" and title.text == "韩家村" and status.text == "生命 8/8"
		and resources.text == "灵力 2/2" and technique_copy.text == "御风诀待命")
	check("required technique actions expand and dim controls while keeping their toggle locked",
		technique_toggle.visible and technique_toggle.disabled and technique_toggle.text == "术法 −"
		and technique_row.visible and not technique_controls.visible
		and technique_controls.modulate != Color.WHITE and eye.visible and not wind.visible)
	display["technique_actions_required"] = false
	display["technique_actions_expanded_by_user"] = false
	var stable_result := WORLD_HUD_COORDINATOR.refresh_hud(hud_controls, display)
	stable_result = WORLD_HUD_COORDINATOR.refresh_hud(hud_controls, display)
	check("unchanged objective and collapsed technique state report no redundant layout refresh",
		not bool(stable_result.get("objective_changed", true))
		and not bool(stable_result.get("layout_changed", true)) and not technique_row.visible)

	var prompt_panel := PanelContainer.new()
	var prompt := Label.new()
	prompt_panel.add_child(prompt)
	var controls_hint := Label.new()
	var interaction_controls := {"prompt_label": prompt, "prompt_panel": prompt_panel, "controls_hint_label": controls_hint}
	var interaction_display := {
		"target_id": "", "target_label": "", "action_copy": "",
		"fallback_prompt": "靠近地图标记，再按 E 互动", "controls_copy": "WASD",
		"player_ui_mounted": false, "previous_target_id": "previous_target",
	}
	var interaction_result := WORLD_HUD_COORDINATOR.refresh_interaction(interaction_controls, interaction_display)
	check("interaction presentation has an explicit fallback and reports target changes",
		prompt.text == "靠近地图标记，再按 E 互动" and prompt_panel.visible and controls_hint.text == "WASD"
		and bool(interaction_result.get("interaction_changed", false)))
	interaction_display["target_id"] = "gather_firewood"
	interaction_display["target_label"] = "拾取柴捆"
	interaction_display["action_copy"] = "E 互动"
	interaction_display["interaction_copy"] = "拾取柴捆"
	interaction_display["interaction_action"] = "E 互动"
	interaction_display["previous_target_id"] = ""
	interaction_display["previous_interaction_copy"] = ""
	interaction_display["previous_interaction_action"] = ""
	interaction_display["player_ui_mounted"] = true
	interaction_result = WORLD_HUD_COORDINATOR.refresh_interaction(interaction_controls, interaction_display)
	check("mounted interaction UI hides the duplicate map prompt and exposes the explicit action state",
		not prompt_panel.visible and prompt.text == "拾取柴捆  ·  E 互动"
		and str(interaction_result.get("interaction_copy", "")) == "拾取柴捆"
		and str(interaction_result.get("interaction_action", "")) == "E 互动")
	interaction_display["previous_target_id"] = "gather_firewood"
	interaction_display["previous_interaction_copy"] = "拾取柴捆"
	interaction_display["previous_interaction_action"] = "E 互动"
	interaction_result = WORLD_HUD_COORDINATOR.refresh_interaction(interaction_controls, interaction_display)
	check("unchanged interaction state does not request another signal emission",
		not bool(interaction_result.get("interaction_changed", true)))

	var practice_panel := PanelContainer.new()
	var practice_status := Label.new()
	var options := HBoxContainer.new()
	var settings := Button.new()
	var start := Button.new()
	var mode_button := Button.new()
	var clear := Button.new()
	var loadout := Button.new()
	var practice_controls := {
		"panel": practice_panel, "status_label": practice_status, "options_row": options,
		"settings_button": settings, "start_button": start,
		"mode_buttons": {"advanced": mode_button}, "clear_button": clear,
		"loadout_buttons": {"impact_drill": loadout},
	}
	var practice_display := {
		"visible": true, "status_copy": "进阶规则", "options_visible": true,
		"status_visible": true, "settings_copy": "收起设置 −", "start_copy": "开始进阶对练",
		"mode_states": {"advanced": {"visible": true, "disabled": false, "text": "✓ 进阶对练"}},
		"clear_disabled": false,
		"loadout_states": {"impact_drill": {"disabled": false, "selected": true, "base_copy": "冲击配置"}},
	}
	check("practice view model refreshes visible settings and selected mode/loadout controls",
		WORLD_HUD_COORDINATOR.refresh_practice_panel(practice_controls, practice_display)
		and practice_panel.visible and options.visible and practice_status.visible
		and settings.text == "收起设置 −" and start.text == "开始进阶对练"
		and mode_button.visible and not mode_button.disabled and mode_button.text == "✓ 进阶对练"
		and not clear.disabled and not loadout.disabled and loadout.text == "✓ 冲击配置")
	practice_display["visible"] = false
	WORLD_HUD_COORDINATOR.refresh_practice_panel(practice_controls, practice_display)
	check("practice readiness can hide its existing scene-owned panel on refresh", not practice_panel.visible)
	objective.free()
	title.free()
	status.free()
	resources.free()
	technique_copy.free()
	eye.free()
	wind.free()
	technique_toggle.free()
	technique_row.free()
	technique_controls.free()
	controls_panel.free()
	prompt_panel.free()
	controls_hint.free()
	practice_panel.free()
	practice_status.free()
	options.free()
	settings.free()
	start.free()
	mode_button.free()
	clear.free()
	loadout.free()

func _assert_opening_family_progress_contract() -> void:
	var family := FRMCampaignState.new()
	for flag_id: String in [
		"frm_gathered_firewood", "frm_gathered_red_berries", "frm_spoke_with_family", "frm_third_uncle_visit"
	]:
		family.flags[flag_id] = false
	check("family dialogue refuses to start before both gathering prerequisites",
		OPENING_FAMILY_PROGRESS.family_dialogue_state(family) == &"gathering_incomplete")
	check("an interrupted or unrelated family dialogue leaves chapter progress unchanged",
		OPENING_FAMILY_PROGRESS.complete_family_dialogue(family, false) == &"unrelated_dialogue"
		and not family.has_flag("frm_spoke_with_family"))
	check("third-uncle arrival remains blocked until family departure is completed",
		OPENING_FAMILY_PROGRESS.third_uncle_visit_state(family) == &"family_incomplete"
		and not OPENING_FAMILY_PROGRESS.third_uncle_prompt_available(family)
		and not OPENING_FAMILY_PROGRESS.commit_third_uncle_visit(family))
	family.set_flag("frm_gathered_firewood")
	check("family dialogue still waits for the red-berry return after firewood gathering",
		OPENING_FAMILY_PROGRESS.family_dialogue_state(family) == &"gathering_incomplete")
	family.set_flag("frm_gathered_red_berries")
	check("family dialogue becomes available after both authored gathering steps",
		OPENING_FAMILY_PROGRESS.family_dialogue_state(family) == &"ready")
	check("the matching family dialogue completes once and cannot settle twice",
		OPENING_FAMILY_PROGRESS.complete_family_dialogue(family, true) == &"completed"
		and OPENING_FAMILY_PROGRESS.family_dialogue_state(family) == &"already_completed"
		and OPENING_FAMILY_PROGRESS.third_uncle_prompt_available(family)
		and OPENING_FAMILY_PROGRESS.complete_family_dialogue(family, true) == &"already_completed")
	check("third-uncle visit commits once after the family conversation",
		OPENING_FAMILY_PROGRESS.third_uncle_visit_state(family) == &"ready"
		and OPENING_FAMILY_PROGRESS.commit_third_uncle_visit(family)
		and OPENING_FAMILY_PROGRESS.third_uncle_visit_state(family) == &"already_visited"
		and not OPENING_FAMILY_PROGRESS.third_uncle_prompt_available(family)
		and not OPENING_FAMILY_PROGRESS.commit_third_uncle_visit(family))
	var restored_family := FRMCampaignState.new()
	restored_family.receive_data(family.get_data())
	check("family and third-uncle receipts survive the existing campaign save contract",
		restored_family.has_flag("frm_spoke_with_family") and restored_family.has_flag("frm_third_uncle_visit"))
	family.free()
	restored_family.free()

func _assert_peak_bottle_progress_contract() -> void:
	var bottle := FRMCampaignState.new()
	bottle.flags["frm_mo_refused_weapon_lessons"] = false
	bottle.flags["frm_zhang_tie_observed_bout"] = false
	bottle.flags["frm_green_bottle_found"] = false
	bottle.flags["frm_peak_foot_injury"] = false
	bottle.flags["frm_chapter_two_complete"] = false
	check("green-bottle trigger rejects missing prior CH0010 actions",
		PEAK_BOTTLE_PROGRESS.discovery_state(bottle) == &"prerequisites_incomplete"
		and not PEAK_BOTTLE_PROGRESS.commit_discovery(bottle)
		and not bottle.has_flag("frm_green_bottle_found"))
	bottle.set_flag("frm_mo_refused_weapon_lessons")
	check("green-bottle trigger still waits for Zhang's observation after Mo's refusal",
		PEAK_BOTTLE_PROGRESS.discovery_state(bottle) == &"prerequisites_incomplete")
	bottle.set_flag("frm_zhang_tie_observed_bout")
	check("green-bottle discovery becomes ready after both CH0010 prerequisites",
		PEAK_BOTTLE_PROGRESS.discovery_state(bottle) == &"ready")
	check("green-bottle trigger commits its one-time discovery and injury flags",
		PEAK_BOTTLE_PROGRESS.commit_discovery(bottle)
		and bottle.has_flag("frm_green_bottle_found")
		and bottle.has_flag("frm_peak_foot_injury")
		and PEAK_BOTTLE_PROGRESS.discovery_state(bottle) == &"already_found"
		and not PEAK_BOTTLE_PROGRESS.commit_discovery(bottle))
	check("chapter completion settles after World applies the original reward effects",
		PEAK_BOTTLE_PROGRESS.complete_chapter(bottle)
		and bottle.has_flag("frm_chapter_two_complete")
		and not PEAK_BOTTLE_PROGRESS.complete_chapter(bottle))
	var restored_bottle := FRMCampaignState.new()
	restored_bottle.receive_data(bottle.get_data())
	check("green-bottle chapter receipt survives the existing campaign save contract",
		restored_bottle.has_flag("frm_green_bottle_found")
		and restored_bottle.has_flag("frm_peak_foot_injury")
		and restored_bottle.has_flag("frm_chapter_two_complete"))
	bottle.free()
	restored_bottle.free()

func _assert_route_progress_component_contract() -> void:
	var event_gate := Callable(self, "_route_test_event_gate")
	var story_committed := Callable(self, "_route_test_story_committed")
	var village := FRMCampaignState.new()
	check("village departure gate stays closed before the authored tasks", not WORLD_ROUTE_PROGRESS.is_open("village_departure", village, event_gate, story_committed))
	for flag_id: String in ["frm_gathered_firewood", "frm_gathered_red_berries", "frm_spoke_with_family", "frm_third_uncle_visit"]:
		village.set_flag(flag_id)
	_route_test_event_gate_result = false
	check("village departure also waits for its Host receipt", not WORLD_ROUTE_PROGRESS.is_open("village_departure", village, event_gate, story_committed)
		and _route_test_event_gate_arguments == ["frm_event_departure_from_home", "frm.story.departure.completed"])
	_route_test_event_gate_result = true
	check("village departure opens after the Host receipt", WORLD_ROUTE_PROGRESS.is_open("village_departure", village, event_gate, story_committed))
	check("unknown base gates stay closed", not WORLD_ROUTE_PROGRESS.is_open("unregistered_route_gate", village, event_gate, story_committed))
	check("unknown gates keep the existing generic locked-route message", WORLD_ROUTE_PROGRESS.gate_copy("unregistered_route_gate") == "当前路线暂未开放。")
	village.free()

	var town := FRMCampaignState.new()
	town.set_flag("frm_qingniu_rest")
	check("town escort stays closed until both authored steps are complete", not WORLD_ROUTE_PROGRESS.is_open("qixuan_escort", town, event_gate, story_committed))
	town.set_flag("frm_wang_hufa_escort")
	check("town escort opens after both authored steps are complete", WORLD_ROUTE_PROGRESS.is_open("qixuan_escort", town, event_gate, story_committed))
	town.free()

	var home_override := FRMCampaignState.new()
	check("scene-specific home departure remains outside the base gate set", not WORLD_ROUTE_PROGRESS.is_open("home_departure", home_override, event_gate, story_committed))
	var home_snapshot := WORLD_ROUTE_PROGRESS.snapshot("home_departure", home_override)
	check("a route rollback snapshot does not stage campaign state", home_override.last_map_id == "frm_map_rural_village")
	WORLD_ROUTE_PROGRESS.stage("home_departure", home_override, "frm_map_qingniu_town", story_committed, home_snapshot)
	check("an accepted scene-specific route still stages its map handoff", not home_snapshot.is_empty() and home_override.last_map_id == "frm_map_qingniu_town")
	check("a failed scene-specific route can restore its map handoff", WORLD_ROUTE_PROGRESS.rollback_failed_transfer(home_override, home_snapshot) and home_override.last_map_id == "frm_map_rural_village")
	home_override.free()

	var committed_route := FRMCampaignState.new()
	committed_route.set_chapter("u4_frm_gc_return_home")
	committed_route.set_flag("frm_seven_xuan_departure_started")
	_route_test_story_committed_result = false
	check("town return stays closed while its Host raid receipt is pending", not WORLD_ROUTE_PROGRESS.is_open("u4_return_to_village", committed_route, event_gate, story_committed)
		and _route_test_story_arguments == ["frm_event_caixia_raid", "frm.story.caixia_raid.completed"])
	_route_test_story_committed_result = true
	check("town return opens with the committed chapter, departure and Host facts", WORLD_ROUTE_PROGRESS.is_open("u4_return_to_village", committed_route, event_gate, story_committed))
	committed_route.free()

	_assert_route_rollback_case("stable_valley_return", ["frm_ritual_room_destroyed", "frm_quhun_named", "frm_yu_dead"], "u3_frm_gc_mo_confrontation", 15, 5, {
		"flags": {"frm_six_months_later": true}, "chapter_id": "u3_frm_gc_valley_physician",
		"protagonist_age_min": 16, "protagonist_age_max": 17, "changchun_gong_layer": 6
	})
	_assert_route_rollback_case("poisoned_elder_call", ["frm_six_months_later", "frm_medical_duties_taken", "frm_valley_bell_rule_set"], "u3_frm_gc_valley_physician", 16, 6, {
		"flags": {"frm_poisoned_elder_call_received": true}
	})
	_assert_route_rollback_case("return_from_treatment", [], "u4_frm_gc_caixia_conflict", 16, 6, {
		"chapter_id": "u4_frm_gc_li_chang_treatment"
	})
	_assert_route_rollback_case("caixia_infiltration", ["frm_wind_art_training_completed", "frm_wind_art_used", "frm_luo_yan_step_used", "frm_fireball_close_contact_used"], "u3_frm_gc_hidden_preparation", 16, 6, {
		"flags": {"frm_caixia_infiltration_started": true}, "chapter_id": "u4_frm_gc_caixia_conflict"
	})
	_assert_route_rollback_case("leave_seven_xuan", [], "frm_opening", 10, 0, {
		"flags": {"frm_seven_xuan_departure_started": true}, "chapter_id": "u4_frm_gc_return_home"
	})

func _assert_route_rollback_case(gate: String, setup_flags: Array, chapter_id: String,
		age: int, layer: int, expected_staged: Dictionary) -> void:
	_route_test_story_committed_result = false
	var campaign := FRMCampaignState.new()
	for flag_id: String in FRMCampaignState.FLAG_IDS:
		campaign.flags[flag_id] = false
	campaign.set_chapter(chapter_id)
	if age > 10:
		campaign.set_protagonist_age_range(age, age)
	if layer > 0:
		campaign.set_changchun_gong_layer(layer)
	for flag_id: String in setup_flags:
		campaign.set_flag(flag_id)
	campaign.last_map_id = "frm_map_rural_village"
	var before := campaign.get_data().duplicate(true)
	var snapshot: Dictionary = WORLD_ROUTE_PROGRESS.snapshot(gate, campaign)
	WORLD_ROUTE_PROGRESS.stage(gate, campaign, "frm_map_qingniu_town", Callable(self, "_route_test_story_committed"), snapshot)
	var staged := campaign.get_data()
	var staged_matches: bool = not snapshot.is_empty() and staged.get("last_map_id", "") == "frm_map_qingniu_town"
	for field: String in expected_staged:
		if field == "flags":
			var expected_flags: Dictionary = expected_staged["flags"]
			for flag_id: String in expected_flags:
				staged_matches = staged_matches and bool(staged.get("flags", {}).get(flag_id, false)) == bool(expected_flags[flag_id])
		else:
			staged_matches = staged_matches and staged.get(field) == expected_staged[field]
	check("%s stages the prior route behavior" % gate, staged_matches)
	campaign.set_flag("frm_li_girl_observed")
	var expected_after_rollback := before.duplicate(true)
	expected_after_rollback["flags"]["frm_li_girl_observed"] = true
	expected_after_rollback["revision"] = int(expected_after_rollback["revision"]) + 1
	check("%s failure restores all staged fields and preserves unrelated Host progress" % gate,
		WORLD_ROUTE_PROGRESS.rollback_failed_transfer(campaign, snapshot)
		and campaign.get_data() == expected_after_rollback)
	campaign.free()

func _route_test_event_gate(event_id: String, story_flag_id: String) -> bool:
	_route_test_event_gate_arguments = [event_id, story_flag_id]
	return _route_test_event_gate_result

func _route_test_story_committed(event_id: String, story_flag_id: String) -> bool:
	_route_test_story_arguments = [event_id, story_flag_id]
	return _route_test_story_committed_result

func _count_nodes(node: Node) -> int:
	var count := 1
	for child in node.get_children():
		count += _count_nodes(child)
	return count

func _count_audio_nodes(node: Node) -> int:
	var count := 1 if node is AudioStreamPlayer or node is AudioStreamPlayer2D or node is AudioStreamPlayer3D else 0
	for child in node.get_children():
		count += _count_audio_nodes(child)
	return count

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_EXPLORATION_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_EXPLORATION_FAIL " + label)

func _finish() -> void:
	_collect_runtime_metrics = false
	var load_start_callback := Callable(self, "_record_scene_transition_start")
	var load_complete_callback := Callable(self, "_record_scene_transition_complete")
	if SceneManager.load_start.is_connected(load_start_callback):
		SceneManager.load_start.disconnect(load_start_callback)
	if SceneManager.load_complete.is_connected(load_complete_callback):
		SceneManager.load_complete.disconnect(load_complete_callback)
	var current := get_tree().root.get_node_or_null("Level")
	if current != null:
		current.queue_free()
		await _wait_frames(3)
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	print("FRM_EXPLORATION_RESULT passed=%d failed=%d" % [passed, failed.size()])
	for label in failed:
		printerr("FRM_EXPLORATION_FAILURE ", label)
	get_tree().quit(0 if failed.is_empty() else 1)
