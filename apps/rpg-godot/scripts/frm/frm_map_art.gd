class_name FRMMapArt
extends Node2D
## Small code-drawn, rights-clear internal map treatment for the sourced opening.
## The map landmarks carry source IDs; geometry is illustrative gameplay adaptation.

const MAP_ART_BOUNDS := Rect2(Vector2.ZERO, Vector2(1024, 576))
const SHENSHOU_VALLEY_MAP_ID := "frm_map_shenshou_valley"
const MAP_LABEL_EDGE_MARGIN := 8.0
const MAP_LABEL_FONT_SIZE := 10
const NAVIGATION_LABEL_FONT_SIZE := 13
const MAP_LABEL_MAX_TEXT_WIDTH := 190.0
const NAVIGATION_LABEL_MAX_TEXT_WIDTH := 220.0
const PEAK_RETURN_LABEL_OFFSET := 44.0
const SCENE_AMBIENCE_REDRAW_INTERVAL := 0.12
const FRM_VALLEY_MODULAR_ART_TRIAL_ENV := "FRM_VALLEY_MODULAR_ART_TRIAL"
const PEAK_SCREE_PRESENTATION_SCRIPT := preload("res://scripts/frm/frm_peak_scree_presentation.gd")
const FOUR_MAP_TRIAL_ROOT := "internal_art/four-map-reuse-kit-v01/assets"
const MAP_SURFACE_TRIAL_ROOT := "internal_art/map-surface-dot01/assets"
const VILLAGE_MATERIAL_TRIAL_ROOT := "internal_art/village-material-dot01"
const POOL_RAVINE_MATERIAL_TRIAL_ROOT := "internal_art/pool-ravine-material-dot01"
const PRIVATE_ART_LOADER := preload("res://scripts/frm/frm_private_art_loader.gd")
const PRIVATE_ART_BUNDLE_LOADER := preload("res://scripts/frm/reuse/frm_private_art_bundle_loader.gd")
const GATE_CLIFF_TRIAL_ASSETS := {
	"ground": ["gatecliff-runtime-dot01/gate_cliff_ground_v01.png", "fc49229a60706c88961a7d51e509c249d3ff6e3852e616f6f8b233400aea4a7f", Vector2i(1024, 576)],
	"stream": ["gatecliff-runtime-dot01/gate_cliff_stream_accent_v01.png", "afa0ce1bbed794833a3759e94f5275b7a8ca998d9d1df8398a9256b9bc01d1b9", Vector2i(136, 40)],
	"paths": ["gatecliff-runtime-dot02/gate_cliff_navigation_paths_v01.png", "a23ecb8693fb6ae860622a0cf2baafb8fad8d00cb6a0d6e793ea5ffb94cbd5e7", Vector2i(1024, 576)],
}
const CREEK_AUDIO_TRIAL_ENV := "FRM_VALLEY_CREEK_AUDIO_TRIAL"
const CREEK_AUDIO_PATH_ENV := "FRM_VALLEY_CREEK_AUDIO_PATH"
const CREEK_AUDIO_RELATIVE_PATH := "internal_art/audio-runtime-kit-v01/quiet_creek_loop_8s.wav"
const CREEK_AUDIO_SHA256 := "501703e3818e376b073c204dd1719d5cf0123400dc2945389468058b61a84bd3"
const VILLAGE_MATERIAL_TRIAL_ASSETS := {
	"houses": ["village_three_houses_material_skin_v03.png", "b2253e3e435a3290fa2b415871425c37bd06a8d0822c1f9d3b3fbf854fee50b0", Vector2i(520, 184)],
	"trees": ["village_woodland_T02_material_v01.png", "2b079338ec59f53453956c4732e74a54ba5d4aef23f4c47e5847df5d872450bb", Vector2i(328, 152)],
}
const POOL_RAVINE_MATERIAL_TRIAL_ASSETS := {
	"u3_frm_map_hidden_pool": {
		"ground": ["pool/pool_ground_material_v01.png", "78ccadccfe9395064e187048f0578228f60153231565bf638cb102f7176773d2", Vector2i(1024, 576)],
		"paths": ["pool/pool_paths_material_v01.png", "ed7fa364d926bf9344b89fdbeaac687334ebabf70a73bb14cc0f0b6d8196bb0c", Vector2i(1024, 576)],
		"water": ["pool/pool_water_material_v02.png", "b86555c3db1c3f89a4850d3cccd1a1498edf6e397fde94b4d48a266e91a06dea", Vector2i(416, 160)],
	},
	"u3_frm_map_hidden_ravine": {
		"ground": ["ravine/ravine_ground_material_v02.png", "03a6dd24e7cd749b794464348d512d4e79b8a63c74713749ebdfadcd23f4f7f0", Vector2i(1024, 576)],
		"paths": ["ravine/ravine_paths_material_v01.png", "3a914de309b4d00987f05ec3131cdaf6e5108960953fe4dad96ed8eee4d1b230", Vector2i(1024, 576)],
	},
}
const FOUR_MAP_TRIAL_ASSETS := {
	"frm_map_shenshou_valley": [
		["valley-runtime-dot01/valley_ground_v01.png", "f19635415c0abb216ebf12ac587292290e8b30b0601058bf6728efdb98f77bc3", Vector2i(1024, 576), Vector2.ZERO],
		["valley-runtime-dot01/valley_paths_v01.png", "4d69bd915bcbfd28da2a10e8f86222531216ec5d84cdee5c4f01592482e8f97d", Vector2i(1024, 576), Vector2.ZERO],
		["valley-runtime-dot02/valley_stone_house_v01.png", "f77537419e3ebb8ea80ff329612ace6af27fc0011695c2cdf1197a01ea60e091", Vector2i(288, 192), Vector2(200, 104)],
		["valley-runtime-dot03/valley_rim_tree_v01.png", "e27f5700d8ed614c28a61c34f8d746a99205e6cdf751d8ab9052873a2f945768", Vector2i(64, 64), Vector2(50, 300)],
		["valley-runtime-dot04/valley_herb_plots_W03reuse_v01.png", "f837b2c1da7307e355100ebf5d39d883ef6d84d9a0f3282f2dde84f7411f7bf0", Vector2i(272, 112), Vector2(536, 294)],
		["valley-runtime-dot05/valley_spring_W03reuse_v01.png", "b376bfb7fbd222bb31cd0b59911d7f9e11b7c86bfa0131564556d3f71b24b7c7", Vector2i(200, 64), Vector2(444, 488)],
		["valley-runtime-dot06/valley_study_corner_v01.png", "63e5ee3a0dc61f5049bd98d2729d6bfa56d98cff43b726e9d95fc973f69d658e", Vector2i(112, 104), Vector2(552, 164)],
	],
	"frm_map_rural_village": [
		["valley-runtime-dot01/valley_ground_v01.png", "f19635415c0abb216ebf12ac587292290e8b30b0601058bf6728efdb98f77bc3", Vector2i(1024, 576), Vector2.ZERO],
		["village-runtime-dot03/village_navigation_paths_v01.png", "a088ddab3cce2acbe93cc9f4261ea6c8b33a0016d620f3856120b31ff6615e7e", Vector2i(1024, 576), Vector2.ZERO],
		["village-runtime-dot01/village_three_houses_v01.png", "7089d6ef22e1e2e5793c465b6ac11298ce5ff5d7e6ec88913d5364efebd3c8f5", Vector2i(520, 184), Vector2(72, 124)],
		["village-runtime-dot02/village_woodland_edge_treeReuse_v01.png", "0c3ac851420a100af7442880835039e614746a646b34528d84b45c0280804b8a", Vector2i(328, 152), Vector2(698, 48)],
	],
	"frm_map_qingniu_town": [
		["valley-runtime-dot01/valley_ground_v01.png", "f19635415c0abb216ebf12ac587292290e8b30b0601058bf6728efdb98f77bc3", Vector2i(1024, 576), Vector2.ZERO],
		["town-runtime-dot03/qingniu_navigation_paths_v01.png", "55d26b77e2543149950b273ff03bb4de9db4e7987c8e665578fd699f066b0eab", Vector2i(1024, 576), Vector2.ZERO],
		["town-runtime-dot02/qingniu_background_houses_reuse_v01.png", "e88ae8e62b59a67479af5bbb4950535a0720518a61516324bbde388fc8bb78d7", Vector2i(888, 168), Vector2(80, 92)],
		["town-runtime-dot01/qingniu_inn_DOT06reuse_v01.png", "825fc4cf660864dca0b21cc0e8f7a23753ff787177c5e66635df65be9691afc2", Vector2i(296, 168), Vector2(320, 256)],
	],
	"frm_map_caixia_intake_route": [
		["caixia-runtime-dot03/caixia_cool_ridge_ground_v01.png", "a49394f5d4b3766ac55f9b49c65354fb3b49962cb665da19bead6dbdc408ec7d", Vector2i(1024, 576), Vector2.ZERO],
		["caixia-runtime-dot01/caixia_navigation_paths_v01.png", "c04ba6d8cd8ac47f4b3a554307773e753f4a647edab114e34b970d50b5540604", Vector2i(1024, 576), Vector2.ZERO],
		["caixia-runtime-dot02/caixia_bamboo_clusters_v01.png", "1646f3f9b3e151d9b469df449916f463fd01634b4581f9192a6caf4a2f5662b6", Vector2i(304, 216), Vector2(128, 152)],
		["caixia-runtime-dot02/caixia_rock_shelves_v01.png", "b6d1d8ef69a171ca001112dca0c7114172291e1b3343072281fc8ae39bd16abb", Vector2i(184, 112), Vector2(432, 152)],
	],
}
const MAP_SURFACE_TRIAL_ASSETS := {
	"frm_map_rural_village": {
		"ground": ["village/village_grass_ground_v02.png", "f894d10734bc6f753d5ead78f3a2de6d0dc26cd0ffc49becf23ec52fdf1a2636", Vector2i(1024, 576)],
		"paths": ["village/village_dirt_paths_v02.png", "496a5481be04dfc5eeffe04d85abe2f50dbad5ed57cc0da828749d61bf6f9c2e", Vector2i(1024, 576)],
	},
	"frm_map_qingniu_town": {
		"ground": ["village/village_grass_ground_v02.png", "f894d10734bc6f753d5ead78f3a2de6d0dc26cd0ffc49becf23ec52fdf1a2636", Vector2i(1024, 576)],
		"paths": ["town_caixia/town_paths_v01.png", "428f2a8d74f2cf22b22229175ba9719f3369d219483f38a8701eb869c032c818", Vector2i(1024, 576)],
	},
	"frm_map_caixia_intake_route": {
		"ground": ["town_caixia/caixia_ground_v01.png", "5806fb788a9638c19fa6e2bed6a7c9af40f140dd209f47a8314ae00d49d62717", Vector2i(1024, 576)],
		"paths": ["town_caixia/caixia_paths_v01.png", "d6d580c99a78e08a0b86496a4a7401e1113e0144247d9b5f5291b3aa515e33ac", Vector2i(1024, 576)],
	},
}
# Source asset anchor is (32, 36); these are its supplied image top-left positions.
const VALLEY_MODULAR_TREE_TOP_LEFTS := [
	Vector2(50, 300), Vector2(116, 271), Vector2(894, 280), Vector2(947, 322),
]

var map_id := "frm_map_rural_village":
	set(value):
		if map_id == value:
			return
		map_id = value
		if is_inside_tree():
			_load_four_map_trial()
			_sync_creek_audio()
		_scene_ambience_elapsed = 0.0
		set_process(map_id in ["frm_map_rural_village", "frm_map_qingniu_town", "frm_map_caixia_intake_route", "frm_map_shenshou_valley", "frm_map_red_water_peak"])
		if map_id == "frm_map_red_water_peak":
			_mount_peak_scree_presentation()
		queue_redraw()
@export var show_valley_title := true
var landmarks: Array[Dictionary] = []
var navigation_target_id := ""
var _internal_valley_trial_texture: Texture2D
var _four_map_trial_textures: Array[Texture2D] = []
var _map_surface_trial_textures: Dictionary = {}
var _village_material_trial_textures: Dictionary = {}
var _pool_ravine_material_trial_textures: Dictionary = {}
var _gate_cliff_trial_textures: Dictionary = {}
var _scene_ambience_elapsed := 0.0
var _scene_ambience_phase := 0.0
var _peak_scree_presentation: Node2D
var _creek_audio_player: AudioStreamPlayer
var _creek_audio_fade: Tween

func _ready() -> void:
	_load_four_map_trial()
	_configure_creek_audio_trial()
	_sync_creek_audio()
	set_process(map_id in ["frm_map_rural_village", "frm_map_qingniu_town", "frm_map_caixia_intake_route", "frm_map_shenshou_valley", "frm_map_red_water_peak"])
	if map_id == "frm_map_red_water_peak":
		_mount_peak_scree_presentation()

func _configure_creek_audio_trial() -> void:
	if OS.get_environment(CREEK_AUDIO_TRIAL_ENV) != "1":
		return
	var candidate_path := OS.get_environment(CREEK_AUDIO_PATH_ENV).strip_edges()
	if candidate_path.is_empty():
		candidate_path = "res://" + CREEK_AUDIO_RELATIVE_PATH
		if not FileAccess.file_exists(candidate_path):
			candidate_path = OS.get_executable_path().get_base_dir().path_join(CREEK_AUDIO_RELATIVE_PATH)
	if not FileAccess.file_exists(candidate_path) or FileAccess.get_sha256(candidate_path).to_lower() != CREEK_AUDIO_SHA256:
		print("FRM_VALLEY_CREEK_AUDIO_REJECTED fallback=silent")
		return
	var stream := AudioStreamWAV.load_from_file(candidate_path)
	if stream == null or stream.mix_rate != 48000:
		print("FRM_VALLEY_CREEK_AUDIO_REJECTED reason=decode_or_rate fallback=silent")
		return
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = 384000
	_creek_audio_player = AudioStreamPlayer.new()
	_creek_audio_player.name = "ValleyCreekAmbienceTrial"
	_creek_audio_player.bus = "SFX"
	_creek_audio_player.volume_db = -60.0
	_creek_audio_player.max_polyphony = 1
	_creek_audio_player.stream = stream
	add_child(_creek_audio_player)
	print("FRM_VALLEY_CREEK_AUDIO_ACTIVE sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % CREEK_AUDIO_SHA256)

func _sync_creek_audio() -> void:
	if not is_instance_valid(_creek_audio_player):
		return
	if is_instance_valid(_creek_audio_fade):
		_creek_audio_fade.kill()
	if map_id == SHENSHOU_VALLEY_MAP_ID:
		if not _creek_audio_player.playing:
			_creek_audio_player.volume_db = -60.0
			_creek_audio_player.play()
		_creek_audio_fade = create_tween()
		_creek_audio_fade.tween_property(_creek_audio_player, "volume_db", -12.0, 0.25)
	elif _creek_audio_player.playing:
		_creek_audio_fade = create_tween()
		_creek_audio_fade.tween_property(_creek_audio_player, "volume_db", -60.0, 0.25)
		_creek_audio_fade.tween_callback(_creek_audio_player.stop)

func _mount_peak_scree_presentation() -> void:
	if is_instance_valid(_peak_scree_presentation):
		return
	_peak_scree_presentation = Node2D.new()
	_peak_scree_presentation.name = "PeakScreePresentation"
	_peak_scree_presentation.set_script(PEAK_SCREE_PRESENTATION_SCRIPT)
	_peak_scree_presentation.z_index = 13
	_peak_scree_presentation.z_as_relative = false
	add_child(_peak_scree_presentation)

func _process(delta: float) -> void:
	if map_id not in ["frm_map_rural_village", "frm_map_qingniu_town", "frm_map_caixia_intake_route", "frm_map_shenshou_valley", "frm_map_red_water_peak"]:
		return
	_scene_ambience_phase = fposmod(_scene_ambience_phase + delta / 2.4, 1.0)
	_scene_ambience_elapsed += delta
	if _scene_ambience_elapsed < SCENE_AMBIENCE_REDRAW_INTERVAL:
		return
	_scene_ambience_elapsed = fposmod(_scene_ambience_elapsed, SCENE_AMBIENCE_REDRAW_INTERVAL)
	queue_redraw()

const PLAYABLE_BOUNDS := FRMWorldGeometry.PLAYABLE_BOUNDS

func _draw() -> void:
	if map_id == SHENSHOU_VALLEY_MAP_ID and not _four_map_trial_textures.is_empty():
		_draw_four_map_trial()
	elif map_id == SHENSHOU_VALLEY_MAP_ID and _internal_valley_trial_texture != null:
		draw_texture_rect(_internal_valley_trial_texture, MAP_ART_BOUNDS, false)
		_draw_internal_valley_trial_captions()
	elif not _four_map_trial_textures.is_empty():
		_draw_four_map_trial()
	elif not _gate_cliff_trial_textures.is_empty():
		_draw_gate_cliff()
	else:
		_draw_default_map()
	for landmark in landmarks:
		_draw_landmark(landmark)


func _draw_default_map() -> void:
	if not _pool_ravine_material_trial_textures.is_empty():
		_draw_pool_ravine_material_trial()
		return
	var ground := Color("344c37")
	draw_rect(PLAYABLE_BOUNDS, ground)
	_draw_grass()
	match map_id:
		"frm_map_rural_village": _draw_village()
		"frm_map_qingniu_town": _draw_town()
		"frm_map_caixia_intake_route": _draw_mountain_route()
		"frm_map_shenshou_valley": _draw_valley()
		"frm_map_red_water_peak": _draw_peak()
		"u3_frm_map_caixia_gate_cliff": _draw_gate_cliff()
		"u3_frm_map_hidden_pool": _draw_hidden_pool()
		"u3_frm_map_hidden_ravine": _draw_hidden_ravine()
		"u3_frm_map_mo_ritual_room": _draw_mo_ritual_room()
		"u3_frm_map_li_chang_courtyard": _draw_li_chang_courtyard()

func set_landmarks(value: Array[Dictionary]) -> void:
	landmarks = value.duplicate(true)
	queue_redraw()

func set_navigation_target(target_id: String) -> void:
	if navigation_target_id == target_id:
		return
	navigation_target_id = target_id
	queue_redraw()


func set_internal_valley_trial_texture(texture: Texture2D) -> void:
	_internal_valley_trial_texture = texture
	queue_redraw()

func has_internal_valley_trial_texture() -> bool:
	return map_id == SHENSHOU_VALLEY_MAP_ID and _internal_valley_trial_texture != null

func has_internal_painted_navigation() -> bool:
	return has_internal_valley_trial_texture() or not _four_map_trial_textures.is_empty() or not _pool_ravine_material_trial_textures.is_empty() or not _gate_cliff_trial_textures.is_empty()

func _load_four_map_trial() -> void:
	_four_map_trial_textures.clear()
	_map_surface_trial_textures.clear()
	_village_material_trial_textures.clear()
	_load_pool_ravine_material_trial()
	_load_gate_cliff_trial()
	var valley_modular_opt_in := map_id != SHENSHOU_VALLEY_MAP_ID or OS.get_environment(FRM_VALLEY_MODULAR_ART_TRIAL_ENV) == "1"
	if OS.get_environment("FRM_FOUR_MAP_ART_TRIAL") != "1" or not valley_modular_opt_in or not FOUR_MAP_TRIAL_ASSETS.has(map_id):
		queue_redraw()
		return
	var fallback_label := "existing_valley_ink_or_procedural" if map_id == SHENSHOU_VALLEY_MAP_ID else "existing_map"
	var root := OS.get_executable_path().get_base_dir().path_join(FOUR_MAP_TRIAL_ROOT)
	if OS.has_feature("editor"):
		root = "res://" + FOUR_MAP_TRIAL_ROOT
	var loaded: Array[Texture2D] = []
	for entry: Array in FOUR_MAP_TRIAL_ASSETS[map_id]:
		var path := root.path_join(str(entry[0]))
		if not FileAccess.file_exists(path) or FileAccess.get_sha256(path).to_lower() != str(entry[1]):
			print("FRM_FOUR_MAP_TRIAL_REJECTED map=%s asset=%s reason=missing_or_sha fallback=%s" % [map_id, entry[0], fallback_label])
			queue_redraw()
			return
		var image := Image.new()
		if image.load(path) != OK or image.get_size() != entry[2]:
			print("FRM_FOUR_MAP_TRIAL_REJECTED map=%s asset=%s reason=decode_or_size fallback=%s" % [map_id, entry[0], fallback_label])
			queue_redraw()
			return
		loaded.append(ImageTexture.create_from_image(image))
	_four_map_trial_textures = loaded
	if map_id == SHENSHOU_VALLEY_MAP_ID:
		print("FRM_VALLEY_MODULAR_ART_TRIAL_ACTIVE map=%s layers=%d scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL fallback=existing_valley_ink_or_procedural" % [map_id, loaded.size()])
	else:
		print("FRM_FOUR_MAP_TRIAL_ACTIVE map=%s assets=%d scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [map_id, loaded.size()])
	_load_map_surface_trial_overrides()
	_load_village_material_trial_overrides()
	queue_redraw()

func _load_gate_cliff_trial() -> void:
	_gate_cliff_trial_textures.clear()
	if map_id != "u3_frm_map_caixia_gate_cliff" or OS.get_environment("FRM_GATE_CLIFF_ART_TRIAL") != "1":
		return
	var root := OS.get_executable_path().get_base_dir().path_join("internal_art")
	if OS.has_feature("editor"):
		root = "res://internal_art"
	_gate_cliff_trial_textures = PRIVATE_ART_BUNDLE_LOADER.load_bundle(GATE_CLIFF_TRIAL_ASSETS, root)
	if _gate_cliff_trial_textures.is_empty():
		print("FRM_GATE_CLIFF_TRIAL_REJECTED fallback=procedural_map")
	else:
		print("FRM_GATE_CLIFF_TRIAL_ACTIVE source_pr=96 layers=3 scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")

func _load_pool_ravine_material_trial() -> void:
	_pool_ravine_material_trial_textures.clear()
	if OS.get_environment("FRM_POOL_RAVINE_MATERIAL_ART_TRIAL") != "1" or not POOL_RAVINE_MATERIAL_TRIAL_ASSETS.has(map_id):
		return
	var root := OS.get_executable_path().get_base_dir().path_join(POOL_RAVINE_MATERIAL_TRIAL_ROOT)
	if OS.has_feature("editor"):
		root = "res://" + POOL_RAVINE_MATERIAL_TRIAL_ROOT
	var loaded: Dictionary = PRIVATE_ART_BUNDLE_LOADER.load_bundle(POOL_RAVINE_MATERIAL_TRIAL_ASSETS[map_id], root)
	if loaded.is_empty():
		print("FRM_POOL_RAVINE_MATERIAL_TRIAL_REJECTED map=%s fallback=procedural_map" % map_id)
		return
	_pool_ravine_material_trial_textures = loaded
	print("FRM_POOL_RAVINE_MATERIAL_TRIAL_ACTIVE map=%s layers=%d scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [map_id, loaded.size()])

func _draw_pool_ravine_material_trial() -> void:
	draw_texture_rect(_pool_ravine_material_trial_textures["ground"], MAP_ART_BOUNDS, false)
	if map_id == "u3_frm_map_hidden_pool":
		draw_texture_rect(_pool_ravine_material_trial_textures["water"], Rect2(316, 272, 416, 160), false)
		draw_rect(Rect2(38, 384, 112, 118), Color("564c39"))
		draw_rect(Rect2(56, 404, 76, 78), Color("263a33"))
		_draw_tree(Vector2(78, 317), 32)
	draw_texture_rect(_pool_ravine_material_trial_textures["paths"], MAP_ART_BOUNDS, false)
	if map_id == "u3_frm_map_hidden_pool":
		_draw_caption(Vector2(178, 89), "隐秘小水潭 · 仅作游戏化探索范围")
		_draw_caption(Vector2(34, 522), "树洞与狭窄通道")
	else:
		for center in [Vector2(326, 381), Vector2(426, 286), Vector2(575, 286), Vector2(726, 401), Vector2(446, 391), Vector2(802, 142)]:
			_draw_thorn_patch(center)
		draw_colored_polygon(PackedVector2Array([Vector2(604, 335), Vector2(615, 318), Vector2(626, 335), Vector2(620, 357), Vector2(610, 357)]), Color("76684e"))
		_draw_caption(Vector2(42, 83), "隐蔽沟底 · 荆棘间的往返步道")
		_draw_caption(Vector2(78, 524), "入口 · 沿沟底或上侧小径前行")
		_draw_caption(Vector2(300, 126), "荆棘缺口")
		_draw_caption(Vector2(400, 535), "沟底石堆")
		_draw_caption(Vector2(823, 524), "回墨大夫石屋")
		_draw_caption(Vector2(616, 349), "试步场")

func _load_village_material_trial_overrides() -> void:
	_village_material_trial_textures.clear()
	if map_id != "frm_map_rural_village" or OS.get_environment("FRM_VILLAGE_MATERIAL_ART_TRIAL") != "1":
		return
	var root := OS.get_executable_path().get_base_dir().path_join(VILLAGE_MATERIAL_TRIAL_ROOT)
	if OS.has_feature("editor"):
		root = "res://" + VILLAGE_MATERIAL_TRIAL_ROOT
	var loaded: Dictionary = PRIVATE_ART_BUNDLE_LOADER.load_bundle(VILLAGE_MATERIAL_TRIAL_ASSETS, root)
	if loaded.is_empty():
		print("FRM_VILLAGE_MATERIAL_TRIAL_REJECTED fallback=existing_four_map_trial")
		return
	_village_material_trial_textures = loaded
	print("FRM_VILLAGE_MATERIAL_TRIAL_ACTIVE layers=2 scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL")


func _load_map_surface_trial_overrides() -> void:
	_map_surface_trial_textures.clear()
	if OS.get_environment("FRM_MAP_SURFACE_ART_TRIAL") != "1" or not MAP_SURFACE_TRIAL_ASSETS.has(map_id):
		return
	if _four_map_trial_textures.is_empty():
		print("FRM_MAP_SURFACE_TRIAL_DISABLED map=%s reason=four_map_base_unavailable fallback=procedural_map" % map_id)
		return
	var root := OS.get_executable_path().get_base_dir().path_join(MAP_SURFACE_TRIAL_ROOT)
	if OS.has_feature("editor"):
		root = "res://" + MAP_SURFACE_TRIAL_ROOT
	var loaded: Dictionary = {}
	for layer in ["ground", "paths"]:
		var entry: Array = MAP_SURFACE_TRIAL_ASSETS[map_id][layer]
		var path := root.path_join(str(entry[0]))
		if not FileAccess.file_exists(path) or FileAccess.get_sha256(path).to_lower() != str(entry[1]):
			print("FRM_MAP_SURFACE_TRIAL_REJECTED map=%s layer=%s reason=missing_or_sha fallback=existing_four_map_trial" % [map_id, layer])
			return
		var image := Image.new()
		if image.load(path) != OK or image.get_size() != entry[2]:
			print("FRM_MAP_SURFACE_TRIAL_REJECTED map=%s layer=%s reason=decode_or_size fallback=existing_four_map_trial" % [map_id, layer])
			return
		loaded[layer] = ImageTexture.create_from_image(image)
	_map_surface_trial_textures = loaded
	print("FRM_MAP_SURFACE_TRIAL_ACTIVE map=%s assets=%d scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL fallback=existing_four_map_trial" % [map_id, loaded.size()])

func _draw_four_map_trial() -> void:
	var entries: Array = FOUR_MAP_TRIAL_ASSETS[map_id]
	for index in range(_four_map_trial_textures.size()):
		var size: Vector2i = entries[index][2]
		var origin: Vector2 = entries[index][3]
		var texture: Texture2D = _four_map_trial_textures[index]
		if index == 0 and _map_surface_trial_textures.has("ground"):
			texture = _map_surface_trial_textures["ground"]
		elif index == 1 and _map_surface_trial_textures.has("paths"):
			texture = _map_surface_trial_textures["paths"]
		elif map_id == "frm_map_rural_village" and index == 2 and _village_material_trial_textures.has("houses"):
			texture = _village_material_trial_textures["houses"]
		elif map_id == "frm_map_rural_village" and index == 3 and _village_material_trial_textures.has("trees"):
			texture = _village_material_trial_textures["trees"]
		if map_id == SHENSHOU_VALLEY_MAP_ID and index == 3:
			for tree_top_left: Vector2 in VALLEY_MODULAR_TREE_TOP_LEFTS:
				draw_texture_rect(texture, Rect2(tree_top_left, Vector2(size)), false)
		else:
			draw_texture_rect(texture, Rect2(origin, Vector2(size)), false)
	match map_id:
		"frm_map_rural_village":
			_draw_village_wood_bundle(Vector2(265, 407))
			_draw_village_berry_bush(Vector2(424, 264))
			var hearth_flicker := 0.5 + 0.5 * sin(_scene_ambience_phase * TAU + 0.7)
			draw_circle(Vector2(116, 243), 18.0, Color(1.0, 0.72, 0.40, 0.025 + hearth_flicker * 0.04))
			_draw_caption(Vector2(72, 83), "韓家村 · 山脚采集小路")
			_draw_caption(Vector2(842, 340), "青牛镇")
			_draw_caption(Vector2(746, 520), "进山小径")
		"frm_map_qingniu_town":
			var sign_font := ThemeDB.fallback_font
			draw_string_outline(sign_font, Vector2(453, 321), "青牛客店", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 2, Color("342b25"))
			draw_string(sign_font, Vector2(453, 321), "青牛客店", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("fff0c5"))
			_draw_town_lantern(Vector2(558, 328))
			_draw_caption(Vector2(365, 294), "客店后院")
			_draw_caption(Vector2(58, 82), "青牛镇 · 城外客店")
		"frm_map_caixia_intake_route":
			_draw_mountain_mist()
			draw_line(Vector2(688, 125), Vector2(797, 271), Color("362f29", 0.72), 5.0)
			draw_line(Vector2(695, 121), Vector2(804, 267), Color("bd9b69", 0.86), 2.0)
			for index in range(5):
				var rope_point := Vector2(704 + index * 20, 137 + index * 26)
				draw_line(rope_point, rope_point + Vector2(-7, 12), Color("d0b179", 0.76), 2.0)
			_draw_caption(Vector2(58, 86), "七玄門外山 · 入門試路")
			_draw_caption(Vector2(62, 540), "竹坡")
			_draw_caption(Vector2(465, 178), "岩壁")
			_draw_caption(Vector2(752, 134), "繩索路段")
		"frm_map_shenshou_valley":
			# The static spring image replaces only its former painted bed. Keep the
			# existing ambience glints above it, along with live scenery and actors.
			_draw_spring_runoff_glints()
			_draw_internal_valley_trial_captions()


func _draw_internal_valley_trial_captions() -> void:
	# The image's painted trails are illustrative only. Live HUD directions and
	# world-space target markers remain the gameplay navigation authority.
	if show_valley_title:
		_draw_caption(Vector2(52, 82), "神手谷 · 药圃与练习场")
	_draw_caption(Vector2(221, 145), "墨大夫居处")

func _draw_grass() -> void:
	for x in range(22, 1010, 58):
		for y in range(22, 560, 48):
			var seed_value := x * 13 + y * 7
			var px := float(x + (seed_value % 23) - 11)
			var py := float(y + ((seed_value / 3) % 17) - 8)
			draw_line(Vector2(px, py), Vector2(px + 3, py - 5), Color(0.51, 0.61, 0.39, 0.42), 1.0)

func _draw_path(points: PackedVector2Array, color := Color("a9956b"), width := 46.0) -> void:
	for index in range(points.size() - 1):
		draw_line(points[index], points[index + 1], Color(0.15, 0.20, 0.16, 0.7), width + 7.0, true)
		draw_line(points[index], points[index + 1], color, width, true)
		draw_line(points[index], points[index + 1], Color(0.76, 0.67, 0.48, 0.35), 2.0, true)

func _draw_house(rect: Rect2, wall: Color, roof: Color) -> void:
	draw_rect(Rect2(rect.position + Vector2(5, 7), rect.size), Color(0.13, 0.17, 0.13, 0.55))
	draw_rect(rect, wall)
	var roof_points := PackedVector2Array([
		rect.position + Vector2(-8, 12), rect.position + Vector2(rect.size.x * 0.5, -17),
		rect.position + Vector2(rect.size.x + 8, 12)
	])
	draw_colored_polygon(roof_points, roof)
	draw_line(rect.position + Vector2(0, 12), rect.position + Vector2(rect.size.x, 12), Color(0.23, 0.20, 0.17), 2.0)

func _draw_village() -> void:
	# A pale, forked footpath makes the first objectives read as one short walk:
	# gathering spots branch off the village lane, then lead back to the family home.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 146), Vector2(116, 76), Vector2(274, 118), Vector2(438, 64),
		Vector2(610, 126), Vector2(710, 58), Vector2(710, 0), Vector2(0, 0)
	]), Color("53654a", 0.42))
	var village_main_path := PackedVector2Array([
		Vector2(40, 380), Vector2(210, 350), Vector2(390, 370), Vector2(650, 345), Vector2(950, 380)
	])
	_draw_path(village_main_path, Color("aa956b"), 58)
	_draw_path(PackedVector2Array([Vector2(151, 366), Vector2(148, 331), Vector2(146, 290)]), Color("b9a67d"), 24)
	_draw_path(PackedVector2Array([Vector2(383, 369), Vector2(404, 335), Vector2(424, 296)]), Color("b9a67d"), 22)
	_draw_village_ground_detail(village_main_path)
	var family_home := Rect2(88, 192, 118, 95)
	var rear_home := Rect2(275, 150, 132, 104)
	var east_home := Rect2(470, 205, 108, 90)
	_draw_house(family_home, Color("988765"), Color("713f35"))
	_draw_house(rear_home, Color("a4936d"), Color("63483c"))
	_draw_house(east_home, Color("8e805f"), Color("7c4a39"))
	# The nearest house is the opening home; warm openings give the family stop a
	# distinct landmark without changing any interaction point or collision.
	var hearth_flicker := 0.5 + 0.5 * sin(_scene_ambience_phase * TAU + 0.7)
	draw_circle(Vector2(116, 243), 18.0, Color(1.0, 0.72, 0.40, 0.025 + hearth_flicker * 0.04))
	_draw_village_house_details(
		family_home, Color("713f35"), Rect2(146, 245, 15, 39),
		Rect2(108, 236, 16, 15), Rect2(), true
	)
	_draw_village_house_details(
		rear_home, Color("63483c"), Rect2(330, 207, 22, 44),
		Rect2(294, 185, 23, 18), Rect2(366, 185, 23, 18)
	)
	_draw_village_house_details(
		east_home, Color("7c4a39"), Rect2(526, 239, 20, 43),
		Rect2(483, 234, 21, 17), Rect2()
	)
	# The wood and berry silhouettes echo the two nearby gathering interactions.
	_draw_village_wood_bundle(Vector2(265, 407))
	_draw_village_berry_bush(Vector2(424, 264))
	draw_rect(Rect2(710, 40, 290, 510), Color(0.20, 0.31, 0.26, 0.48))
	for index in range(7):
		var x := 730.0 + index * 42.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 28, 160), Vector2(x, 56 + index % 3 * 14), Vector2(x + 30, 160)]), Color(0.30, 0.42, 0.31, 0.78))
		_draw_tree(Vector2(x, 168), 16.0)
	_draw_caption(Vector2(72, 83), "韓家村 · 山脚采集小路")
	_draw_caption(Vector2(842, 340), "青牛镇")
	_draw_caption(Vector2(746, 520), "进山小径")

func _draw_village_house_details(
	rect: Rect2,
	roof_color: Color,
	door_rect: Rect2,
	window_rect: Rect2,
	extra_window_rect := Rect2(),
	warm_window := false
) -> void:
	var roof_peak := Vector2(rect.get_center().x, rect.position.y - 17.0)
	var roof_eaves := Vector2(rect.position.x + rect.size.x * 0.5 + 8.0, rect.position.y + 12.0)
	var roof_left_eave := Vector2(rect.position.x - 8.0, roof_eaves.y)
	var roof_span := rect.size.x * 0.5 + 8.0
	var roof_highlight := roof_color.lightened(0.18)
	roof_highlight.a = 0.58
	for row in range(1, 5):
		var progress := float(row) / 5.0
		var row_y := lerpf(roof_peak.y + 2.0, roof_eaves.y - 1.0, progress)
		var row_span := roof_span * (row_y - roof_peak.y) / (roof_eaves.y - roof_peak.y)
		var row_left := Vector2(roof_peak.x - row_span, row_y)
		var row_right := Vector2(roof_peak.x + row_span, row_y)
		draw_line(row_left, row_right, Color(0.18, 0.16, 0.15, 0.56), 1.4)
		draw_line(row_left + Vector2(0.0, 1.5), row_right + Vector2(0.0, 1.5), roof_highlight, 0.8)
		var tile_count := row + 2
		for tile in range(tile_count):
			var seam_x := lerpf(row_left.x, row_right.x, (float(tile) + 0.5) / float(tile_count))
			var stagger := 2.0 if (row + tile) % 2 == 0 else -2.0
			draw_line(Vector2(seam_x, row_y - 1.0), Vector2(seam_x + stagger, row_y + 3.5), Color(0.20, 0.17, 0.15, 0.48), 0.9)
	draw_line(roof_left_eave, roof_eaves, Color("382f2b", 0.9), 3.0)
	draw_line(roof_eaves, Vector2(rect.position.x + rect.size.x + 8.0, roof_eaves.y), Color("382f2b", 0.9), 3.0)
	draw_line(roof_left_eave + Vector2(0.0, 2.0), Vector2(rect.position.x + rect.size.x + 8.0, roof_eaves.y + 2.0), Color("c39a6a", 0.65), 1.0)
	draw_circle(Vector2(rect.get_center().x, rect.position.y - 2.0), 3.2, Color("4e3b32", 0.85))
	draw_circle(Vector2(rect.get_center().x, rect.position.y - 2.0), 1.0, Color("d3ac76", 0.65))

	var beam_color := Color("5a4434", 0.78)
	var beam_highlight := Color("c3a272", 0.5)
	for post_x in [rect.position.x + 7.0, rect.end.x - 7.0]:
		draw_line(Vector2(post_x, rect.position.y + 14.0), Vector2(post_x, rect.end.y - 8.0), beam_color, 2.6)
		draw_line(Vector2(post_x + 1.0, rect.position.y + 16.0), Vector2(post_x + 1.0, rect.end.y - 10.0), beam_highlight, 0.8)
	draw_line(Vector2(rect.position.x + 7.0, rect.position.y + 19.0), Vector2(rect.end.x - 7.0, rect.position.y + 19.0), beam_color, 2.4)
	draw_line(Vector2(rect.position.x + 7.0, rect.end.y - 9.0), Vector2(rect.end.x - 7.0, rect.end.y - 9.0), beam_color, 2.0)

	var foundation_y := rect.end.y - 6.0
	var stone_count := maxi(5, int(rect.size.x / 15.0))
	var stone_width := (rect.size.x - 8.0) / float(stone_count)
	for stone_index in range(stone_count):
		var stone_left := rect.position.x + 4.0 + float(stone_index) * stone_width
		var stone_right := stone_left + stone_width - 1.0
		var stone_color := Color("796d57", 0.88) if stone_index % 2 == 0 else Color("89795d", 0.88)
		draw_colored_polygon(PackedVector2Array([
			Vector2(stone_left, foundation_y + 2.0), Vector2(stone_left + 2.0, foundation_y),
			Vector2(stone_right - 1.0, foundation_y + 1.0), Vector2(stone_right, foundation_y + 5.0),
			Vector2(stone_left + 1.0, foundation_y + 6.0)
		]), stone_color)
		draw_line(Vector2(stone_left + 2.0, foundation_y + 1.0), Vector2(stone_right - 2.0, foundation_y + 2.0), Color("baa37b", 0.48), 0.8)

	if window_rect.size.x > 0.0 and window_rect.size.y > 0.0:
		_draw_village_window(window_rect, warm_window)
	if extra_window_rect.size.x > 0.0 and extra_window_rect.size.y > 0.0:
		_draw_village_window(extra_window_rect, false)
	_draw_village_door(door_rect)

func _draw_village_window(rect: Rect2, warm: bool) -> void:
	draw_rect(rect.grow(2.0), Color("4e3d32"))
	if warm:
		var hearth_flicker := 0.5 + 0.5 * sin(_scene_ambience_phase * TAU + 0.7)
		draw_rect(rect, Color(0.72 + hearth_flicker * 0.18, 0.57 + hearth_flicker * 0.15, 0.33 + hearth_flicker * 0.1))
	else:
		draw_rect(rect, Color("8b7957"))
	draw_line(Vector2(rect.get_center().x, rect.position.y + 1.0), Vector2(rect.get_center().x, rect.end.y - 1.0), Color("514135"), 2.0)
	draw_line(Vector2(rect.position.x + 1.0, rect.get_center().y), Vector2(rect.end.x - 1.0, rect.get_center().y), Color("514135"), 2.0)
	draw_line(Vector2(rect.position.x, rect.end.y + 2.0), Vector2(rect.end.x, rect.end.y + 2.0), Color("d2b47f", 0.8), 2.0)

func _draw_village_door(rect: Rect2) -> void:
	draw_rect(rect.grow(2.0), Color("4a382e"))
	draw_rect(rect, Color("75553d"))
	for board in range(1, 3):
		var board_x := rect.position.x + rect.size.x * float(board) / 3.0
		draw_line(Vector2(board_x, rect.position.y + 3.0), Vector2(board_x, rect.end.y - 3.0), Color("4e3c30", 0.72), 1.1)
	draw_line(Vector2(rect.position.x + 2.0, rect.position.y + 3.0), Vector2(rect.end.x - 2.0, rect.position.y + 3.0), Color("bd9765", 0.62), 1.0)
	draw_circle(Vector2(rect.end.x - 3.5, rect.get_center().y + 3.0), 1.6, Color("d7b671"))

func _draw_village_ground_detail(road_points: PackedVector2Array) -> void:
	_draw_ellipse(Vector2(148.0, 307.0), Vector2(38.0, 16.0), Color(0.27, 0.24, 0.19, 0.18))
	for step in range(7):
		var step_center := Vector2(147.0 + float(step) * 0.65, 294.0 + float(step) * 10.5)
		var half_width := 8.0 + float(step % 2)
		_draw_ellipse(step_center + Vector2(0.0, 4.0), Vector2(half_width, 4.2), Color(0.15, 0.17, 0.15, 0.42))
		draw_colored_polygon(PackedVector2Array([
			step_center + Vector2(-half_width, 0.0), step_center + Vector2(-half_width * 0.5, -4.0),
			step_center + Vector2(half_width * 0.55, -3.0), step_center + Vector2(half_width, 0.5),
			step_center + Vector2(half_width * 0.55, 3.0), step_center + Vector2(-half_width * 0.65, 3.5)
		]), Color("9e9070", 0.9))
		draw_line(step_center + Vector2(-half_width * 0.5, -2.6), step_center + Vector2(half_width * 0.45, -2.0), Color("ded0a9", 0.62), 1.0)

	for segment in range(road_points.size() - 1):
		for sample in range(1, 9):
			var seed_value := segment * 97 + sample * 31
			var center := road_points[segment].lerp(road_points[segment + 1], float(sample) / 9.0)
			var stone := center + Vector2(float(seed_value % 13 - 6) * 0.7, float(seed_value % 35 - 17))
			var radius := 1.2 + float(seed_value % 3) * 0.45
			var stone_color := Color("d2bf95", 0.34) if sample % 2 == 0 else Color("756348", 0.28)
			draw_circle(stone, radius, stone_color)
			if sample % 3 == 0:
				draw_circle(stone + Vector2(4.0, -2.5), 0.9, Color("e2d0a6", 0.28))

func _draw_village_wood_bundle(center: Vector2) -> void:
	_draw_ellipse(center + Vector2(0, 4), Vector2(25, 8), Color(0.12, 0.17, 0.12, 0.48))
	for index in range(4):
		var offset := float(index) * 5.0
		draw_line(center + Vector2(-18 + offset, -3 - offset * 0.45), center + Vector2(15 + offset, -8 - offset * 0.45), Color("493c30"), 6.0)
		draw_line(center + Vector2(-18 + offset, -3 - offset * 0.45), center + Vector2(15 + offset, -8 - offset * 0.45), Color("a47b4f"), 3.0)

func _draw_village_berry_bush(center: Vector2) -> void:
	for offset in [Vector2(-19, 8), Vector2(0, 0), Vector2(19, 8)]:
		draw_circle(center + offset + Vector2(0, 6), 15.0, Color("304b36"))
		draw_circle(center + offset + Vector2(-3, 2), 11.0, Color("55734a"))
	for berry in [Vector2(-22, -2), Vector2(-10, -9), Vector2(5, -8), Vector2(18, -2), Vector2(0, 5)]:
		draw_circle(center + berry, 3.2, Color("b8514a"))
		draw_circle(center + berry + Vector2(-0.8, -0.8), 1.0, Color("e6a27a"))

func _draw_town() -> void:
	_draw_path(PackedVector2Array([Vector2(12, 420), Vector2(260, 382), Vector2(510, 392), Vector2(750, 354), Vector2(1010, 386)]), Color("b29b70"), 66)
	for index in range(8):
		var x := 95.0 + index * 112.0
		var y := 116.0 + float((index % 3) * 34)
		_draw_house(Rect2(x, y, 78, 65), Color("a08c68"), Color("654d43"))
	draw_rect(Rect2(345, 302, 246, 110), Color("6d5846"))
	draw_rect(Rect2(360, 314, 216, 86), Color("a48d65"))
	# Give the existing inn a readable roofline, timber frame, lattice windows, and sign.
	draw_colored_polygon(PackedVector2Array([
		Vector2(330, 317), Vector2(350, 300), Vector2(378, 282), Vector2(470, 264),
		Vector2(564, 282), Vector2(606, 316), Vector2(596, 323), Vector2(564, 300),
		Vector2(378, 300), Vector2(342, 324)
	]), Color("493a34"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(354, 305), Vector2(382, 287), Vector2(470, 271), Vector2(557, 287),
		Vector2(588, 307), Vector2(563, 296), Vector2(380, 296)
	]), Color("765448"))
	draw_line(Vector2(359, 302), Vector2(577, 302), Color("b08b62", 0.9), 2.0)
	draw_rect(Rect2(360, 324, 216, 7), Color("77583f"))
	for x: float in [365.0, 438.0, 503.0, 570.0]:
		draw_line(Vector2(x, 326), Vector2(x, 400), Color("76563e"), 4.0)
	draw_rect(Rect2(378, 332, 46, 68), Color("332d29"))
	draw_rect(Rect2(382, 336, 38, 64), Color("664b37"))
	draw_line(Vector2(401, 338), Vector2(401, 398), Color("3e342d"), 2.0)
	draw_circle(Vector2(414, 367), 2.0, Color("d3b778"))
	_draw_town_window(Rect2(443, 339, 39, 30))
	_draw_town_window(Rect2(507, 339, 39, 30))
	# The painted sign and lantern belong to the scenery only; the Host targets stay put.
	draw_rect(Rect2(442, 306, 82, 21), Color("453730"))
	draw_rect(Rect2(445, 309, 76, 15), Color("c3a36a"))
	var sign_font := ThemeDB.fallback_font
	draw_string_outline(sign_font, Vector2(453, 321), "青牛客店", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 2, Color("342b25"))
	draw_string(sign_font, Vector2(453, 321), "青牛客店", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("fff0c5"))
	_draw_town_lantern(Vector2(558, 328))
	# A short stone threshold ties the door to the old road without changing its path.
	_draw_ellipse(Vector2(399, 408), Vector2(35, 8), Color(0.15, 0.18, 0.15, 0.38))
	for index in range(3):
		var step_x := 385.0 + index * 14.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(step_x, 405 + index * 2), Vector2(step_x + 10, 403 + index * 2),
			Vector2(step_x + 18, 407 + index * 2), Vector2(step_x + 8, 410 + index * 2)
		]), Color("b9a780", 0.82))
	_draw_caption(Vector2(365, 294), "客店后院")
	_draw_caption(Vector2(58, 82), "青牛镇 · 城外客店")
	for index in range(5):
		draw_circle(Vector2(70 + index * 224, 486), 7, Color("b88e57"))

func _draw_town_window(rect: Rect2) -> void:
	draw_rect(rect.grow(2.0), Color("554236"))
	draw_rect(rect, Color("dbc08a"))
	draw_rect(rect.grow(-4.0), Color("68725d"))
	draw_line(Vector2(rect.get_center().x, rect.position.y + 2.0), Vector2(rect.get_center().x, rect.end.y - 2.0), Color("443b32"), 2.0)
	draw_line(Vector2(rect.position.x + 2.0, rect.get_center().y), Vector2(rect.end.x - 2.0, rect.get_center().y), Color("443b32"), 2.0)

func _draw_town_lantern(center: Vector2) -> void:
	var flame := 0.5 + sin(_scene_ambience_phase * TAU) * 0.5
	draw_line(center + Vector2(0, -24), center + Vector2(0, -9), Color("4e4032"), 2.0)
	draw_circle(center, 21.0, Color(1.0, 0.69, 0.34, 0.04 + flame * 0.035))
	draw_circle(center, 12.0, Color(1.0, 0.72, 0.39, 0.08 + flame * 0.06))
	draw_rect(Rect2(center + Vector2(-7, -8), Vector2(14, 19)), Color("493a2d"))
	draw_rect(Rect2(center + Vector2(-4, -5), Vector2(8, 13)), Color(0.91, 0.62, 0.30, 0.62 + flame * 0.28))
	draw_line(center + Vector2(-9, -8), center + Vector2(9, -8), Color("d2ae70"), 2.0)

func _draw_mountain_route() -> void:
	# Cool, steep ridges distinguish this exposed mountain approach from the open
	# sunlit valley. All relief is painted into the existing background layer.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 286), Vector2(116, 100), Vector2(250, 235), Vector2(416, 40),
		Vector2(586, 205), Vector2(744, 48), Vector2(1024, 255), Vector2(1024, 382),
		Vector2(832, 321), Vector2(694, 350), Vector2(522, 288), Vector2(334, 354),
		Vector2(176, 286), Vector2(0, 360)
	]), Color("526348"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 353), Vector2(172, 225), Vector2(311, 317), Vector2(468, 184),
		Vector2(602, 279), Vector2(753, 165), Vector2(914, 275), Vector2(1024, 249),
		Vector2(1024, 576), Vector2(0, 576)
	]), Color("40564a"))
	# Faceted cliff shoulders frame the crossing without covering its walkable line.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 284), Vector2(116, 100), Vector2(168, 211), Vector2(123, 328),
		Vector2(0, 390)
	]), Color("66735c"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(744, 48), Vector2(1024, 255), Vector2(1024, 352), Vector2(888, 327),
		Vector2(814, 215)
	]), Color("5c6e58"))
	_draw_mountain_mist()
	for index in range(5):
		var ledge_y := 211.0 + index * 25.0
		draw_line(Vector2(12, ledge_y + 32), Vector2(118 + index * 3, ledge_y - 4), Color("829078", 0.42), 2.0)
		draw_line(Vector2(883 + index * 10, ledge_y + 18), Vector2(1011, ledge_y + 54), Color("7b8b70", 0.34), 2.0)

	# The worn lower trail and the high ridge line sit directly under the existing
	# two tested routes. Their geometry mirrors frm_exploration_map.gd unchanged.
	_draw_path(PackedVector2Array([
		Vector2(48, 482), Vector2(194, 430), Vector2(322, 356), Vector2(468, 305),
		Vector2(605, 251), Vector2(766, 244), Vector2(976, 371)
	]), Color("b4a17b"), 30)
	_draw_path(PackedVector2Array([
		Vector2(54, 94), Vector2(226, 80), Vector2(236, 165), Vector2(418, 148),
		Vector2(430, 66), Vector2(650, 70), Vector2(780, 158), Vector2(914, 164),
		Vector2(976, 371)
	]), Color("85937b"), 18)

	# Bamboo marks the lower checkpoint; pale rock shelves make the middle climb
	# legible; the two rope strokes lead the eye toward the high crossing.
	_draw_bamboo_cluster(Vector2(176, 360), 1.05)
	_draw_bamboo_cluster(Vector2(276, 292), 0.82)
	_draw_bamboo_cluster(Vector2(397, 224), 0.72)
	_draw_rock_shelf(Vector2(500, 215), Vector2(120, 75), Color("858777"))
	_draw_rock_shelf(Vector2(564, 188), Vector2(82, 56), Color("9a9882"))
	draw_line(Vector2(688, 125), Vector2(797, 271), Color("362f29", 0.72), 5.0)
	draw_line(Vector2(695, 121), Vector2(804, 267), Color("bd9b69", 0.86), 2.0)
	for index in range(5):
		var rope_point := Vector2(704 + index * 20, 137 + index * 26)
		draw_line(rope_point, rope_point + Vector2(-7, 12), Color("d0b179", 0.76), 2.0)
	_draw_caption(Vector2(58, 86), "七玄門外山 · 入門試路")
	_draw_caption(Vector2(62, 540), "竹坡")
	_draw_caption(Vector2(465, 178), "岩壁")
	_draw_caption(Vector2(752, 134), "繩索路段")

func _draw_mountain_mist() -> void:
	# A faint wind-driven veil stays on the distant left ridge, clear of both trails.
	var phase := _scene_ambience_phase * TAU
	var drift := Vector2(cos(phase) * 12.0, sin(phase * 0.5) * 1.5)
	var breath := 0.5 + 0.5 * sin(phase + 0.8)
	var center := Vector2(92, 251) + drift
	_draw_ellipse(center, Vector2(58, 7), Color(0.78, 0.84, 0.78, 0.10 + breath * 0.045))
	_draw_ellipse(center + Vector2(-19, -1), Vector2(34, 3), Color(0.86, 0.88, 0.80, 0.06 + breath * 0.03))
	_draw_ellipse(center + Vector2(22, 1), Vector2(30, 2), Color(0.86, 0.88, 0.80, 0.06 + breath * 0.03))

func _draw_valley() -> void:
	# A broad, warmer clearing sits below the misted green bowl. The distant
	# triangular ridge rhythm is intentionally unlike the route's sharp cliff faces.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 244), Vector2(100, 118), Vector2(218, 204), Vector2(346, 98),
		Vector2(480, 218), Vector2(634, 111), Vector2(784, 218), Vector2(920, 132),
		Vector2(1024, 209), Vector2(1024, 380), Vector2(0, 374)
	]), Color("65785e"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 286), Vector2(112, 195), Vector2(241, 263), Vector2(376, 170),
		Vector2(512, 270), Vector2(664, 176), Vector2(826, 275), Vector2(946, 204),
		Vector2(1024, 252), Vector2(1024, 430), Vector2(0, 440)
	]), Color("4e684f"))
	# The open bowl leaves a clear center for targets and player silhouettes.
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 364), Vector2(184, 326), Vector2(329, 345), Vector2(492, 310),
		Vector2(690, 334), Vector2(844, 306), Vector2(1024, 342), Vector2(1024, 576),
		Vector2(0, 576)
	]), Color("526944"))

	# Main path matches the tested lower route. A quieter upper stone shelf marks
	# the existing return loop without moving its route or any discovery target.
	_draw_path(PackedVector2Array([
		Vector2(48, 493), Vector2(188, 458), Vector2(352, 432), Vector2(536, 448),
		Vector2(712, 419), Vector2(842, 432), Vector2(976, 493)
	]), Color("aa986f"), 32)
	_draw_path(PackedVector2Array([
		Vector2(64, 166), Vector2(234, 148), Vector2(414, 170), Vector2(602, 145),
		Vector2(795, 168), Vector2(976, 493)
	]), Color("8e9b78"), 20)
	_draw_valley_grass()

	# The doctor's stone house uses a single warm roof silhouette as the valley
	# landmark; the quiet door and wall seams remain below all living actors.
	draw_rect(Rect2(226, 183, 238, 104), Color(0.16, 0.20, 0.16, 0.42))
	draw_rect(Rect2(218, 160, 252, 130), Color("74674e"))
	draw_rect(Rect2(235, 176, 220, 101), Color("a18b64"))
	draw_rect(Rect2(235, 176, 220, 12), Color("c0a97a"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(208, 180), Vector2(344, 110), Vector2(482, 180), Vector2(468, 192),
		Vector2(344, 132), Vector2(222, 192)
	]), Color("574a40"))
	draw_line(Vector2(242, 213), Vector2(448, 213), Color("756a51"), 2.0)
	draw_rect(Rect2(303, 218, 40, 59), Color("43382e"))
	draw_rect(Rect2(310, 224, 26, 50), Color("5b4939"))
	draw_circle(Vector2(331, 248), 2.0, Color("d5b876"))
	draw_rect(Rect2(248, 230, 25, 28), Color("607363"))
	draw_rect(Rect2(401, 230, 25, 28), Color("607363"))
	draw_line(Vector2(260, 231), Vector2(260, 256), Color("c6b080", 0.74), 1.0)
	draw_line(Vector2(413, 231), Vector2(413, 256), Color("c6b080", 0.74), 1.0)

	# Small stepped beds make the existing herb-gathering area read as tended
	# ground. Their low placement and subdued green keep the goal marker dominant.
	_draw_herb_bed(Rect2(542, 300, 146, 54))
	_draw_herb_bed(Rect2(576, 352, 127, 39))
	_draw_herb_bed(Rect2(715, 374, 85, 30))

	# Spring runoff is a shallow, off-path water feature around the existing find.
	_draw_ellipse(Vector2(544, 520), Vector2(94, 26), Color(0.20, 0.39, 0.39, 0.78))
	_draw_ellipse(Vector2(536, 516), Vector2(64, 13), Color(0.43, 0.63, 0.57, 0.76))
	_draw_spring_runoff_glints()
	draw_colored_polygon(PackedVector2Array([
		Vector2(498, 520), Vector2(517, 511), Vector2(535, 516), Vector2(523, 524)
	]), Color("63674e"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(570, 521), Vector2(592, 512), Vector2(609, 519), Vector2(590, 526)
	]), Color("686a50"))

	# Trees stay at the clearing rim, framing rather than covering movement and
	# interaction silhouettes. None of these drawings add collision.
	for center in [Vector2(82, 336), Vector2(148, 307), Vector2(926, 316), Vector2(979, 358)]:
		_draw_tree(center, 21.0)
	if show_valley_title:
		_draw_caption(Vector2(52, 82), "神手谷 · 药圃与练习场")
	_draw_caption(Vector2(221, 145), "墨大夫居处")

func _draw_spring_runoff_glints() -> void:
	for index in range(3):
		var phase := _scene_ambience_phase * TAU + float(index) * TAU / 3.0
		var shimmer := 0.5 + 0.5 * sin(phase)
		var center := Vector2(506.0 + float(index) * 24.0, 514.0 + sin(phase * 0.5) * 1.2)
		var half_width := 3.0 + shimmer * 5.0
		var glint := Color("e5e9c8", 0.18 + shimmer * 0.58)
		draw_line(center - Vector2(half_width, 0.0), center + Vector2(half_width, 1.0), glint, 1.4, true)

func _draw_valley_grass() -> void:
	var tufts := [
		Vector2(92, 365), Vector2(154, 525), Vector2(250, 383), Vector2(288, 510),
		Vector2(386, 374), Vector2(432, 526), Vector2(478, 360), Vector2(636, 382),
		Vector2(756, 520), Vector2(818, 374), Vector2(903, 523), Vector2(962, 390),
	]
	for center: Vector2 in tufts:
		_draw_ellipse(center + Vector2(0, 3), Vector2(10, 4), Color(0.20, 0.27, 0.17, 0.3))
		for blade in range(3):
			var x := center.x + float(blade - 1) * 4.0
			var lift := 5.0 + float((blade + int(center.x)) % 3)
			draw_line(Vector2(x, center.y + 2.0), Vector2(x + 1.5, center.y - lift), Color("9aa474", 0.62), 1.2)
		draw_circle(center + Vector2(8, -1), 1.5, Color("c1ac73", 0.56))

func _draw_bamboo_cluster(center: Vector2, scale_factor: float) -> void:
	var heights: Array[float] = [52.0, 67.0, 58.0, 74.0, 47.0]
	for index in range(heights.size()):
		var x := center.x + (float(index) - 2.0) * 9.0 * scale_factor
		var top: float = center.y - heights[index] * scale_factor
		var base := Vector2(x, center.y)
		var crown := Vector2(x + (float(index % 2) - 0.5) * 4.0, top)
		draw_line(base + Vector2(2, 0), crown + Vector2(2, 0), Color(0.13, 0.22, 0.19, 0.48), 6.0 * scale_factor)
		draw_line(base, crown, Color("819176", 0.88), 2.1 * scale_factor)
		for joint in range(1, 4):
			var joint_point := base.lerp(crown, float(joint) / 4.0)
			draw_line(joint_point + Vector2(-3, 0), joint_point + Vector2(3, 0), Color("a6a486", 0.76), 1.0)
		for leaf_side in [-1.0, 1.0]:
			var leaf_start := crown + Vector2(0, 12.0 * scale_factor)
			var leaf_end := leaf_start + Vector2(leaf_side * 19.0 * scale_factor, -9.0 * scale_factor)
			draw_line(leaf_start, leaf_end, Color("9aa17a", 0.76), 2.0 * scale_factor)

func _draw_rock_shelf(center: Vector2, size: Vector2, fill: Color) -> void:
	var left := center.x - size.x * 0.5
	var right := center.x + size.x * 0.5
	var top := center.y - size.y * 0.5
	var bottom := center.y + size.y * 0.5
	draw_colored_polygon(PackedVector2Array([
		Vector2(left, bottom), Vector2(left + size.x * 0.14, top + size.y * 0.28),
		Vector2(left + size.x * 0.47, top), Vector2(right, top + size.y * 0.2),
		Vector2(right - size.x * 0.08, bottom),
	]), Color(0.12, 0.17, 0.15, 0.52))
	draw_colored_polygon(PackedVector2Array([
		Vector2(left, bottom - 4.0), Vector2(left + size.x * 0.12, top + size.y * 0.32),
		Vector2(left + size.x * 0.46, top), Vector2(right, top + size.y * 0.2),
		Vector2(right - size.x * 0.12, bottom - 7.0),
	]), fill)
	draw_line(Vector2(left + size.x * 0.16, top + size.y * 0.32), Vector2(right - size.x * 0.12, top + size.y * 0.28), Color("cbc5a7", 0.46), 2.0)

func _draw_herb_bed(rect: Rect2) -> void:
	var bed := PackedVector2Array([
		rect.position + Vector2(0, rect.size.y * 0.28),
		rect.position + Vector2(rect.size.x * 0.2, 0),
		rect.position + Vector2(rect.size.x, rect.size.y * 0.18),
		rect.position + Vector2(rect.size.x * 0.82, rect.size.y),
		rect.position + Vector2(rect.size.x * 0.12, rect.size.y * 0.9),
	])
	_draw_ellipse(rect.position + Vector2(rect.size.x * 0.5, rect.size.y * 0.76), Vector2(rect.size.x * 0.48, rect.size.y * 0.32), Color(0.12, 0.17, 0.12, 0.28))
	draw_colored_polygon(bed, Color("3f5941"))
	draw_colored_polygon(PackedVector2Array([
		rect.position + Vector2(5, rect.size.y * 0.34),
		rect.position + Vector2(rect.size.x * 0.21, 5),
		rect.position + Vector2(rect.size.x - 6, rect.size.y * 0.2),
		rect.position + Vector2(rect.size.x * 0.8, rect.size.y - 6),
		rect.position + Vector2(10, rect.size.y * 0.78),
	]), Color("566d49"))
	# CH0005 describes many unnamed herbs in a lush garden, so keep the leaf
	# silhouettes varied and unlabeled instead of implying specific species.
	for row in range(2):
		var row_y := rect.position.y + rect.size.y * (0.40 + float(row) * 0.26)
		draw_line(Vector2(rect.position.x + 14, row_y), Vector2(rect.end.x - 14, row_y + 1.5), Color("344a37", 0.46), 1.8)
	var plant_count := clampi(int(rect.size.x / 23.0), 3, 7)
	var plant_scale := clampf(rect.size.y / 48.0, 0.62, 1.0)
	for index in range(plant_count):
		var x := rect.position.x + 17.0 + float(index) * (rect.size.x - 34.0) / float(plant_count - 1)
		var row_offset := 0.42 if index % 2 == 0 else 0.63
		var base := Vector2(x, rect.position.y + rect.size.y * row_offset)
		_draw_herb_sprig(base, plant_scale, index)

func _draw_herb_sprig(base: Vector2, scale_factor: float, variety: int) -> void:
	var leaf_colors: Array[Color] = [Color("71875a"), Color("839260"), Color("687f54")]
	var stem_height := (16.0 + float(variety % 3) * 3.0) * scale_factor
	var lean := float((variety % 3) - 1) * 1.2 * scale_factor
	var tip := base + Vector2(lean, -stem_height)
	draw_line(base, tip, Color("acb47b"), 1.5 * scale_factor, true)
	var leaf_color: Color = leaf_colors[variety % leaf_colors.size()]
	for pair_index in range(3):
		var anchor := base.lerp(tip, 0.30 + float(pair_index) * 0.23)
		var leaf_length := (7.0 + float((variety + pair_index) % 2) * 2.0) * scale_factor
		for side: float in [-1.0, 1.0]:
			var leaf_tip := anchor + Vector2(side * leaf_length, -leaf_length * 0.24)
			var middle := anchor.lerp(leaf_tip, 0.52)
			var leaf_width := 2.7 * scale_factor
			draw_colored_polygon(PackedVector2Array([
				anchor,
				middle + Vector2(0, -leaf_width),
				leaf_tip,
				middle + Vector2(0, leaf_width),
			]), leaf_color)

func _draw_peak() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0, 306), Vector2(90, 96), Vector2(238, 235), Vector2(381, 46), Vector2(508, 238), Vector2(673, 78), Vector2(840, 228), Vector2(1024, 97), Vector2(1024, 576), Vector2(0, 576)]), Color("3b5046"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(696, 128), Vector2(736, 82), Vector2(844, 92), Vector2(877, 157),
		Vector2(849, 218), Vector2(871, 292), Vector2(840, 357), Vector2(855, 440),
		Vector2(809, 482), Vector2(714, 451), Vector2(692, 362), Vector2(720, 283),
		Vector2(697, 206),
	]), Color("526760"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(706, 142), Vector2(737, 98), Vector2(772, 108), Vector2(752, 177),
		Vector2(768, 232), Vector2(746, 287), Vector2(764, 346), Vector2(742, 421),
		Vector2(714, 357), Vector2(729, 291), Vector2(706, 223), Vector2(727, 173),
	]), Color("697870", 0.88))
	_draw_peak_waterfall()
	_draw_peak_scree()
	for index in range(8):
		var x := 92.0 + float(index) * 63.0
		var y := 390.0 + float(index % 3) * 20.0
		_draw_peak_pine(Vector2(x, y), 12.0 + float(index % 2) * 3.0)
	_draw_path(PackedVector2Array([
		Vector2(25, 470), Vector2(230, 418), Vector2(380, 360),
		Vector2(525, 322), Vector2(702, 348), Vector2(915, 282),
	]), Color("aaa082"), 50)
	_draw_caption(Vector2(54, 76), "赤水峰 · 瀑布边的秋日山径")
	_draw_caption(Vector2(702, 524), "瀑布")

func _draw_peak_waterfall() -> void:
	var water := PackedVector2Array([
		Vector2(764, 109), Vector2(812, 106), Vector2(806, 154), Vector2(821, 205),
		Vector2(804, 256), Vector2(818, 307), Vector2(799, 358), Vector2(814, 414),
		Vector2(798, 454), Vector2(760, 446), Vector2(770, 399), Vector2(752, 349),
		Vector2(766, 296), Vector2(749, 244), Vector2(766, 194), Vector2(752, 148),
	])
	draw_colored_polygon(water, Color("467987", 0.92))
	draw_polyline(PackedVector2Array([
		Vector2(764, 116), Vector2(770, 158), Vector2(758, 200), Vector2(774, 244),
		Vector2(762, 291), Vector2(779, 337), Vector2(767, 385), Vector2(782, 441),
	]), Color("b5d7ce", 0.82), 3.0, true)
	draw_polyline(PackedVector2Array([
		Vector2(803, 112), Vector2(794, 155), Vector2(810, 205), Vector2(793, 255),
		Vector2(807, 306), Vector2(789, 354), Vector2(803, 412), Vector2(791, 443),
	]), Color("8cb9ba", 0.9), 4.0, true)
	for index in range(5):
		var flow := fposmod(_scene_ambience_phase + float(index) * 0.19, 1.0)
		var x := 774.0 + float(index % 3) * 12.0
		var y := 125.0 + flow * 290.0
		draw_line(Vector2(x, y), Vector2(x + (2.0 if index % 2 == 0 else -2.0), y + 20.0), Color("e0eee0", 0.72), 2.0, true)
	_draw_ellipse(Vector2(785, 455), Vector2(86, 24), Color("263f43", 0.88))
	_draw_ellipse(Vector2(785, 451), Vector2(65, 15), Color("5c9292", 0.9))
	draw_arc(Vector2(785, 448), 56.0, PI * 0.08, PI * 0.9, 28, Color("c5ded0", 0.8), 2.0, true)
	for index in range(5):
		var phase := _scene_ambience_phase * TAU + float(index) * 1.25
		var droplet := Vector2(737.0 + float(index) * 22.0, 438.0 + sin(phase) * 5.0)
		draw_circle(droplet, 2.0 + float(index % 2), Color("d1e5d7", 0.52))

func _draw_peak_scree() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(641, 244), Vector2(670, 223), Vector2(700, 236), Vector2(722, 249),
		Vector2(749, 260), Vector2(780, 282), Vector2(795, 301), Vector2(779, 321),
		Vector2(749, 317), Vector2(722, 302), Vector2(695, 296), Vector2(669, 278),
	]), Color("69685a", 0.9))
	draw_colored_polygon(PackedVector2Array([
		Vector2(654, 244), Vector2(674, 231), Vector2(696, 244), Vector2(706, 260),
		Vector2(687, 265), Vector2(668, 258),
	]), Color("a29a82", 0.86))
	_draw_peak_boulder(Vector2(687, 284), Vector2(20, 12), Color("938c77"))
	_draw_peak_boulder(Vector2(709, 296), Vector2(18, 12), Color("b0a58a"))
	_draw_peak_boulder(Vector2(731, 286), Vector2(22, 14), Color("847f70"))
	_draw_peak_boulder(Vector2(755, 304), Vector2(19, 12), Color("a69b83"))
	_draw_peak_boulder(Vector2(775, 291), Vector2(16, 11), Color("77796f"))
	draw_line(Vector2(674, 270), Vector2(702, 286), Color("d2c5a2", 0.68), 1.5, true)
	draw_line(Vector2(719, 272), Vector2(744, 286), Color("d2c5a2", 0.58), 1.3, true)

func _draw_peak_boulder(center: Vector2, size: Vector2, fill: Color) -> void:
	_draw_ellipse(center + Vector2(1, size.y * 0.55), Vector2(size.x * 0.7, size.y * 0.32), Color(0.10, 0.14, 0.13, 0.42))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-size.x, 0), center + Vector2(-size.x * 0.48, -size.y),
		center + Vector2(size.x * 0.38, -size.y * 0.82), center + Vector2(size.x, -size.y * 0.12),
		center + Vector2(size.x * 0.55, size.y * 0.42), center + Vector2(-size.x * 0.62, size.y * 0.38),
	]), fill)
	draw_line(center + Vector2(-size.x * 0.42, -size.y * 0.55), center + Vector2(size.x * 0.2, -size.y * 0.72), Color("d2c6a7", 0.64), 1.2, true)

func _draw_peak_pine(base: Vector2, height: float) -> void:
	draw_line(base, base + Vector2(0, -height), Color("574c3c"), 2.2, true)
	for tier in range(3):
		var y := base.y - height * (0.35 + float(tier) * 0.24)
		var half_width := height * (0.36 - float(tier) * 0.07)
		draw_colored_polygon(PackedVector2Array([
			Vector2(base.x, y - height * 0.25),
			Vector2(base.x - half_width, y + height * 0.2),
			Vector2(base.x + half_width, y + height * 0.2),
		]), Color("506b50") if tier % 2 == 0 else Color("627b59"))

func _draw_gate_cliff() -> void:
	if _gate_cliff_trial_textures.is_empty():
		draw_colored_polygon(PackedVector2Array([
			Vector2(0, 225), Vector2(156, 70), Vector2(335, 218), Vector2(512, 48),
			Vector2(690, 218), Vector2(846, 80), Vector2(1024, 232), Vector2(1024, 576), Vector2(0, 576)
		]), Color("485b4a"))
		_draw_path(PackedVector2Array([Vector2(34, 430), Vector2(230, 381), Vector2(405, 417), Vector2(602, 358), Vector2(842, 398), Vector2(1000, 350)]), Color("9f916e"), 36)
		draw_colored_polygon(PackedVector2Array([Vector2(84, 507), Vector2(104, 486), Vector2(124, 507), Vector2(144, 486), Vector2(164, 507), Vector2(184, 486), Vector2(204, 507)]), Color("8eab9d"))
	else:
		draw_texture_rect(_gate_cliff_trial_textures["ground"], MAP_ART_BOUNDS, false)
		draw_texture_rect(_gate_cliff_trial_textures["stream"], Rect2(76, 478, 136, 40), false)
		draw_texture_rect(_gate_cliff_trial_textures["paths"], MAP_ART_BOUNDS, false)
	for center in [Vector2(325, 330), Vector2(390, 342), Vector2(455, 324), Vector2(700, 300)]:
		draw_circle(center, 8, Color("d2c098"))
		draw_line(center + Vector2(0, 8), center + Vector2(0, 29), Color("b8a17d"), 3)
		draw_line(center + Vector2(-8, 18), center + Vector2(8, 18), Color("b8a17d"), 3)
	_draw_caption(Vector2(38, 82), "彩霞山 · 旁观弟子比试")
	_draw_caption(Vector2(78, 534), "溪边 · 地图范围衔接为适配")

func _draw_hidden_pool() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(200, 70), Vector2(262, 358), Vector2(0, 464)]), Color("455744"))
	draw_colored_polygon(PackedVector2Array([Vector2(1024, 0), Vector2(828, 88), Vector2(774, 340), Vector2(1024, 450)]), Color("3f5445"))
	_draw_ellipse(Vector2(524, 352), Vector2(195, 70), Color("729d9d"))
	_draw_ellipse(Vector2(524, 352), Vector2(140, 40), Color("9eb9aa", 0.75))
	draw_rect(Rect2(38, 384, 112, 118), Color("564c39"))
	draw_rect(Rect2(56, 404, 76, 78), Color("263a33"))
	_draw_tree(Vector2(78, 317), 32)
	_draw_caption(Vector2(178, 89), "隐秘小水潭 · 仅作游戏化探索范围")
	_draw_caption(Vector2(34, 522), "树洞与狭窄通道")

func _draw_hidden_ravine() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(222, 0), Vector2(258, 88), Vector2(224, 154),
		Vector2(270, 232), Vector2(216, 305), Vector2(244, 374), Vector2(190, 430), Vector2(0, 394)
	]), Color("526149"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(1024, 0), Vector2(812, 0), Vector2(784, 94), Vector2(825, 176),
		Vector2(776, 253), Vector2(836, 326), Vector2(788, 399), Vector2(854, 452), Vector2(1024, 398)
	]), Color("485b46"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(228, 0), Vector2(282, 60), Vector2(305, 171), Vector2(278, 282),
		Vector2(314, 390), Vector2(274, 576), Vector2(194, 576), Vector2(244, 432),
		Vector2(214, 304), Vector2(255, 230), Vector2(219, 154)
	]), Color("687258", 0.72))
	draw_colored_polygon(PackedVector2Array([
		Vector2(796, 0), Vector2(742, 76), Vector2(720, 169), Vector2(752, 262),
		Vector2(706, 356), Vector2(746, 460), Vector2(712, 576), Vector2(794, 576),
		Vector2(758, 420), Vector2(824, 329), Vector2(769, 250), Vector2(811, 174), Vector2(770, 83)
	]), Color("647154", 0.72))
	# Two legible ways through the same adapted practice area; both return to the east exit.
	_draw_path(PackedVector2Array([
		Vector2(48, 469), Vector2(250, 445), Vector2(365, 475), Vector2(500, 460),
		Vector2(660, 440), Vector2(820, 458), Vector2(976, 469)
	]), Color("8b7b5e"), 34)
	_draw_path(PackedVector2Array([
		Vector2(48, 469), Vector2(135, 358), Vector2(250, 300), Vector2(245, 210),
		Vector2(360, 165), Vector2(540, 145), Vector2(680, 210), Vector2(800, 320),
		Vector2(900, 390), Vector2(976, 469)
	]), Color("a08a66"), 26)
	for center in [Vector2(326, 381), Vector2(426, 286), Vector2(575, 286), Vector2(726, 401), Vector2(446, 391), Vector2(802, 142)]:
		_draw_thorn_patch(center)
	draw_colored_polygon(PackedVector2Array([
		Vector2(604, 335), Vector2(615, 318), Vector2(626, 335), Vector2(620, 357), Vector2(610, 357)
	]), Color("76684e"))
	_draw_caption(Vector2(42, 83), "隐蔽沟底 · 荆棘间的往返步道")
	_draw_caption(Vector2(78, 524), "入口 · 沿沟底或上侧小径前行")
	_draw_caption(Vector2(300, 126), "荆棘缺口")
	_draw_caption(Vector2(400, 535), "沟底石堆")
	_draw_caption(Vector2(823, 524), "回墨大夫石屋")
	_draw_caption(Vector2(616, 349), "试步场")

func _draw_thorn_patch(center: Vector2) -> void:
	_draw_ellipse(center + Vector2(0, 7), Vector2(31, 12), Color(0.16, 0.23, 0.15, 0.65))
	for offset in [-18.0, -7.0, 5.0, 17.0]:
		var stem := center + Vector2(offset, 10)
		draw_line(stem, stem + Vector2(4, -20 - int(absf(offset)) % 5), Color("89956a"), 3)
		draw_line(stem + Vector2(2, -8), stem + Vector2(-8, -14), Color("a1a274"), 2)
		draw_line(stem + Vector2(3, -12), stem + Vector2(12, -18), Color("a1a274"), 2)

func _draw_mo_ritual_room() -> void:
	draw_rect(Rect2(58, 62, 908, 452), Color("484641"))
	draw_rect(Rect2(80, 83, 864, 408), Color("6c665a"))
	draw_rect(Rect2(106, 110, 812, 356), Color("58544c"))
	draw_circle(Vector2(512, 298), 140, Color("8d7f70"))
	draw_circle(Vector2(512, 298), 112, Color("60594f"))
	draw_circle(Vector2(512, 298), 88, Color("746b5a"))
	for point in [Vector2(512, 144), Vector2(649, 253), Vector2(597, 429), Vector2(427, 429), Vector2(375, 253)]:
		draw_circle(point, 18, Color("8ba0a0"))
		draw_circle(point, 10, Color("b3c2b3"))
	draw_rect(Rect2(828, 146, 96, 208), Color("bba579", 0.38))
	draw_rect(Rect2(866, 146, 58, 208), Color("e0d4a7", 0.26))
	_draw_caption(Vector2(92, 43), "石屋、阵图与青玉 · 路径为封闭叙事空间")
	_draw_caption(Vector2(798, 382), "石门 / 日光")

func _draw_li_chang_courtyard() -> void:
	draw_rect(Rect2(0, 0, 1024, 576), Color("455443"))
	draw_rect(Rect2(77, 62, 870, 450), Color("827960"))
	draw_rect(Rect2(96, 82, 832, 410), Color("a08d6a"))
	_draw_path(PackedVector2Array([Vector2(72, 488), Vector2(242, 437), Vector2(381, 447), Vector2(518, 377), Vector2(720, 405), Vector2(950, 352)]), Color("8e7859"), 34)
	_draw_house(Rect2(364, 152, 292, 152), Color("9f8a67"), Color("675045"))
	draw_rect(Rect2(471, 225, 72, 79), Color("514236"))
	for center in [Vector2(240, 307), Vector2(281, 328), Vector2(746, 307), Vector2(786, 328)]:
		draw_circle(center, 19, Color("43573f"))
		draw_circle(center + Vector2(-5, -5), 7, Color("71835c"))
	_draw_caption(Vector2(85, 54), "李长老住处 · CH0069 抵达范围")
	_draw_caption(Vector2(382, 319), "院内住屋")
	_draw_caption(Vector2(62, 535), "人物只作叙事观察，非可交谈对象")

func _draw_tree(center: Vector2, radius: float) -> void:
	draw_rect(Rect2(center + Vector2(-3, 0), Vector2(6, radius * 0.9)), Color("5e4936"))
	draw_circle(center + Vector2(0, -radius * 0.35), radius, Color("3f6248"))
	draw_circle(center + Vector2(-radius * 0.35, -radius * 0.52), radius * 0.58, Color("57794d"))

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(33):
		var angle := TAU * float(index) / 32.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

func _draw_caption(position: Vector2, copy: String) -> void:
	_draw_readable_label(position, copy, -1.0, 11, Color("e8e1cb"))

func _draw_readable_label(position: Vector2, copy: String, width: float, font_size: int, color: Color) -> void:
	var font := ThemeDB.fallback_font
	draw_string_outline(font, position, copy, HORIZONTAL_ALIGNMENT_LEFT, width, font_size, 2, Color(0.035, 0.05, 0.04, 0.96))
	draw_string(font, position, copy, HORIZONTAL_ALIGNMENT_LEFT, width, font_size, color)

func _draw_landmark(landmark: Dictionary) -> void:
	var point: Vector2 = landmark.get("position", Vector2.ZERO)
	var color: Color = landmark.get("color", Color("dfbf73"))
	var is_navigation_target := _should_draw_landmark_label(landmark)
	var is_optional_practice := str(landmark.get("id", "")) == "g08_optional_practice"
	var is_peak_return_route := _is_peak_return_route(landmark)
	var trial_step := _qixuan_trial_marker_number(str(landmark.get("id", "")))
	if is_navigation_target:
		draw_circle(point, 28.0, Color("e1bd70", 0.3))
		draw_arc(point, 24.0, 0.0, TAU, 32, Color("ffe19a", 0.98), 3.0, true)
	elif is_peak_return_route:
		draw_circle(point, 18.0, Color("e1bd70", 0.22))
		draw_arc(point, 15.0, 0.0, TAU, 32, Color("ffe19a", 0.95), 2.5, true)
	elif is_optional_practice:
		draw_circle(point, 22.0, Color("89d1ac", 0.28))
		draw_arc(point, 18.0, 0.0, TAU, 32, Color("a6e8c4", 0.96), 2.5, true)
	var marker_emphasized := is_navigation_target or is_optional_practice or is_peak_return_route or trial_step > 0
	# Keep the active route/practice readable without covering the painted map
	# in large dark rings for every inactive point of interest.
	var marker_radius := 10.0 if marker_emphasized else 3.0
	var marker_border := 4.0 if marker_emphasized else 1.0
	draw_circle(point, marker_radius + marker_border, Color(0.05, 0.08, 0.06, 0.52))
	var marker_color := color if marker_emphasized else Color(color.r, color.g, color.b, 0.68)
	draw_circle(point, marker_radius, marker_color)
	if is_peak_return_route:
		var font := ThemeDB.fallback_font
		var glyph_width := font.get_string_size("E", HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
		var glyph_position := point + Vector2(-glyph_width * 0.5, 3.2)
		draw_string_outline(font, glyph_position, "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 2, Color("172019"))
		draw_string(font, glyph_position, "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("fff4dc"))
	elif trial_step > 0:
		var font := ThemeDB.fallback_font
		var number := str(trial_step)
		var number_width := font.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		var number_position := point + Vector2(-number_width * 0.5, 3.5)
		draw_string_outline(font, number_position, number, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 2, Color("172019"))
		draw_string(font, number_position, number, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("fff4dc"))
	elif is_navigation_target:
		draw_circle(point, 4, Color("f2ead1"))
	if not is_navigation_target and not is_optional_practice and not is_peak_return_route:
		return
	var label_layout := _landmark_label_layout(landmark, true)
	if label_layout.is_empty():
		return
	var font := ThemeDB.fallback_font
	var label_text := str(label_layout["text"])
	var label_rect: Rect2 = label_layout["rect"]
	var text_position: Vector2 = label_layout["text_position"]
	var font_size := int(label_layout["font_size"])
	if is_navigation_target or is_optional_practice or is_peak_return_route:
		var is_green_practice := is_optional_practice and not is_navigation_target
		var accent := Color("83cda4", 0.96) if is_green_practice else Color("dfbb70", 0.96)
		var text_color := Color("d8f6e4") if is_green_practice else Color("ffe4a4")
		draw_rect(label_rect, Color(0.035, 0.055, 0.047, 0.97))
		draw_rect(label_rect, accent, false, 1.0)
		draw_rect(Rect2(label_rect.position, Vector2(3.0, label_rect.size.y)), text_color)
		draw_string_outline(
			font, text_position, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 1, Color(0.02, 0.03, 0.025, 0.96))
		draw_string(font, text_position, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)
	else:
		draw_string_outline(
			font, text_position, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 2, Color(0.025, 0.04, 0.03, 0.92))
		draw_string(font, text_position, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color("f4edda"))

func _should_draw_landmark_label(landmark: Dictionary) -> bool:
	var target_id := str(landmark.get("id", ""))
	return not navigation_target_id.is_empty() and target_id == navigation_target_id

func _is_peak_return_route(landmark: Dictionary) -> bool:
	return map_id == "frm_map_red_water_peak" and str(landmark.get("id", "")) == "return_to_shenshou_valley"

func _qixuan_trial_marker_number(target_id: String) -> int:
	if map_id != "frm_map_caixia_intake_route":
		return 0
	match target_id:
		"gate_briefing": return 1
		"bamboo_slope": return 2
		"rock_face": return 3
		"rope_climb": return 4
		"noon_cutoff": return 5
		_: return 0


func _landmark_label_layout(landmark: Dictionary, emphasize := false) -> Dictionary:
	var label := str(landmark.get("label", ""))
	if label.is_empty():
		return {}
	var is_peak_return_route := _is_peak_return_route(landmark)
	if is_peak_return_route:
		label = "E · %s" % label
	var is_navigation_target := (
		str(landmark.get("id", "")) == navigation_target_id and not navigation_target_id.is_empty())
	var is_emphasized := is_navigation_target or emphasize or is_peak_return_route
	var font_size := NAVIGATION_LABEL_FONT_SIZE if is_emphasized else MAP_LABEL_FONT_SIZE
	var padding := Vector2(7.0, 4.0) if is_emphasized else Vector2.ZERO
	var maximum_text_width := NAVIGATION_LABEL_MAX_TEXT_WIDTH if is_emphasized else MAP_LABEL_MAX_TEXT_WIDTH
	var font := ThemeDB.fallback_font
	var visible_label := _truncate_map_label(label, font, font_size, maximum_text_width)
	var text_width := font.get_string_size(visible_label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var label_size := Vector2(text_width + padding.x * 2.0, font_size + padding.y * 2.0)
	var point: Vector2 = landmark.get("position", Vector2.ZERO)
	var label_x := point.x + 14.0
	if label_x + label_size.x > MAP_ART_BOUNDS.end.x - MAP_LABEL_EDGE_MARGIN:
		label_x = point.x - 14.0 - label_size.x
	label_x = clampf(label_x, MAP_LABEL_EDGE_MARGIN, MAP_ART_BOUNDS.end.x - MAP_LABEL_EDGE_MARGIN - label_size.x)
	var label_y := point.y - font_size - padding.y - 10.0
	if label_y < MAP_LABEL_EDGE_MARGIN:
		label_y = point.y + 14.0
	if is_peak_return_route:
		label_x = point.x - label_size.x * 0.5
		label_y = point.y - label_size.y - PEAK_RETURN_LABEL_OFFSET
		label_x = clampf(label_x, MAP_LABEL_EDGE_MARGIN, MAP_ART_BOUNDS.end.x - MAP_LABEL_EDGE_MARGIN - label_size.x)
	label_y = clampf(label_y, MAP_LABEL_EDGE_MARGIN, MAP_ART_BOUNDS.end.y - MAP_LABEL_EDGE_MARGIN - label_size.y)
	var label_rect := Rect2(Vector2(label_x, label_y), label_size)
	return {
		"text": visible_label,
		"rect": label_rect,
		"text_position": label_rect.position + Vector2(padding.x, padding.y + font_size),
		"font_size": font_size
	}


func _truncate_map_label(copy: String, font: Font, font_size: int, maximum_width: float) -> String:
	if font.get_string_size(copy, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= maximum_width:
		return copy
	var fitted := ""
	for character in copy:
		var candidate := fitted + character + "…"
		if font.get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > maximum_width:
			break
		fitted += character
	return fitted + "…"
