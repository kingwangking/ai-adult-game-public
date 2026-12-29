extends "res://scripts/frm/frm_world_level.gd"
## Normal CH0001 home-yard consumer. Canonical story outcomes remain Host-owned.

const OPENING_EVENT_ID := "frm_event_departure_from_home"
const OPENING_STORY_FLAG := "frm.story.departure.completed"
const OPENING_TOWN_SCENE := "res://scenes/levels/frm_opening_town.tscn"
const OPENING_TOWN_ARRIVAL := "QingniuFromVillage"
var DEFAULT_MAP_SPACE: FRMOpeningMapSpace = load("res://resources/maps/frm/frm_opening_home_space.tres")
const PREVIEW_TO_WORLD := 1.6

const HOUSE_LEFT := 258.0 * PREVIEW_TO_WORLD
const HOUSE_RIGHT := 472.0 * PREVIEW_TO_WORLD
const HOUSE_TOP := 8.0 * PREVIEW_TO_WORLD
const HOUSE_FRONT := 153.0 * PREVIEW_TO_WORLD
const DOOR_LEFT := 340.0 * PREVIEW_TO_WORLD
const DOOR_RIGHT := 384.0 * PREVIEW_TO_WORLD

@export var map_space: FRMOpeningMapSpace = DEFAULT_MAP_SPACE

var _yard_art_active := false
var _player_art_active := false
var _art_player: PlayerEntity
var _art_player_sprite: AnimatedSprite2D
var _art_player_sprite_was_visible := true
var _art_player_idle_sprite: Sprite2D
var _art_player_walk_sprite: AnimatedSprite2D
var _art_player_walk_animation: StringName = &""
var _author_note: Label
var _home_objective_label: Label
var _home_prompt_label: Label
var _home_feedback_panel: PanelContainer
var _home_feedback_label: Label
var _home_feedback_remaining := 0.0


func _ready() -> void:
	# The Host-mounted UI refreshes its shared world footer periodically. Run this
	# scene's small visibility override after it so the authored yard stays clear
	# without replacing its Esc pause flow or Pause-page Save action.
	process_priority = 100
	map_id = "frm_map_rural_village"
	source_chapters = "BOOK-FRM CH0001 · 韩家院落"
	super._ready()
	if is_in_group("frm_invalid_world"):
		return
	# The full-screen authored yard is the map surface for this scene. Its HUD
	# interaction cue remains the existing FRMWorldLevel focus cue.
	if is_instance_valid(map_art):
		map_art.visible = false
	if is_instance_valid(get_node_or_null("GameCamera2D")):
		(get_node("GameCamera2D") as Camera2D).zoom = Vector2(0.625, 0.625)
	_hide_legacy_hud()
	_build_home_hud()
	_build_author_note()
	_refresh_hud()


func _exit_tree() -> void:
	_restore_player_trial_art()
	super._exit_tree()


func _build_map() -> void:
	# This method is called by the existing FRMWorldLevel._ready(). Keep its
	# save/HUD/Host initialization while substituting only the opening-yard map.
	targets.clear()
	source_chapters = "BOOK-FRM CH0001 · 韩家院落"
	var space := _resolved_map_space()
	var player_start := entities.get_node_or_null("P1") as Node2D
	if player_start != null:
		player_start.position = space.anchors[&"player_start"]
	_build_yard_surface()
	_build_yard_collision()
	_register("gather_firewood", "放好柴捆", space.anchors[&"firewood"], Color("c6915d"), _gather_firewood)
	var firewood_target := _target_by_id("gather_firewood")
	firewood_target["collision_body"] = NodePath("OpeningHomeFirewood")
	_register("enter_home", "进屋见三叔", space.anchors[&"enter_home"], Color("d5b878"), _request_departure_story)
	_add_route("leave_home", "随三叔出发", space.anchors[&"leave_home"],
		"town", OPENING_TOWN_ARRIVAL, "home_departure")
	var departure_route := transfers.get_node_or_null("Route_leave_home") as Transfer
	if departure_route != null:
		departure_route.level_path = OPENING_TOWN_SCENE


func _resolved_map_space() -> FRMOpeningMapSpace:
	if _map_space_is_usable(map_space):
		return map_space
	push_warning("Opening home map-space reference is missing or mismatched; using the valid authored default.")
	return DEFAULT_MAP_SPACE


func _map_space_is_usable(space: FRMOpeningMapSpace) -> bool:
	if space == null or space.map_id != &"frm_map_rural_village" \
		or space.world_bounds != FRMWorldGeometry.PLAYABLE_BOUNDS:
		return false
	for anchor_id: StringName in [&"player_start", &"firewood", &"enter_home", &"leave_home"]:
		if not space.anchors.has(anchor_id) or not space.anchors[anchor_id].is_finite() \
			or not space.world_bounds.has_point(space.anchors[anchor_id]):
			return false
	for collider_id: StringName in space.collision_rects:
		if not _is_opening_home_collision_name(collider_id):
			return false
		var rect: Rect2 = space.collision_rects[collider_id]
		if not rect.position.is_finite() or not rect.size.is_finite() \
			or rect.size.x <= 0.0 or rect.size.y <= 0.0 or not space.world_bounds.encloses(rect):
			return false
	for collider_id: StringName in [
		&"OpeningHomeBackWall", &"OpeningHomeLeftWall", &"OpeningHomeRightWall",
		&"OpeningHomeFrontLeft", &"OpeningHomeFrontRight", &"OpeningHomeFirewood"
	]:
		if not space.collision_rects.has(collider_id):
			return false
	var firewood_anchor: Vector2 = space.anchors[&"firewood"]
	var firewood_collider: Rect2 = space.collision_rects[&"OpeningHomeFirewood"]
	if firewood_anchor.distance_to(firewood_collider.get_center()) > 0.5:
		return false
	for anchor_id: StringName in [&"player_start", &"firewood", &"enter_home", &"leave_home"]:
		var anchor_position: Vector2 = space.anchors[anchor_id]
		for collider_id: StringName in space.collision_rects:
			if anchor_id == &"firewood" and collider_id == &"OpeningHomeFirewood":
				continue
			if space.collision_rects[collider_id].has_point(anchor_position):
				return false
	if not space.art_surface_rects.has(&"yard_surface") or not space.art_surface_z_indices.has(&"yard_surface"):
		return false
	var surface: Rect2 = space.art_surface_rects[&"yard_surface"]
	var surface_z: int = space.art_surface_z_indices[&"yard_surface"]
	if not surface.position.is_finite() or not surface.size.is_finite() \
		or surface.size.x <= 0.0 or surface.size.y <= 0.0 or not space.world_bounds.encloses(surface) \
		or surface_z < -4096 or surface_z > 4096:
		return false
	var fit: Dictionary = space.actor_fit(&"hanli")
	var source_size_value: Variant = fit.get("source_size")
	var alpha_bounds_value: Variant = fit.get("alpha_bounds")
	var foot_pivot_value: Variant = fit.get("foot_pivot")
	var display_height_value: Variant = fit.get("display_height")
	if typeof(source_size_value) != TYPE_VECTOR2 or typeof(alpha_bounds_value) != TYPE_RECT2 \
		or typeof(foot_pivot_value) != TYPE_VECTOR2 \
		or typeof(display_height_value) not in [TYPE_FLOAT, TYPE_INT]:
		return false
	var source_size: Vector2 = source_size_value
	var alpha_bounds: Rect2 = alpha_bounds_value
	var foot_pivot: Vector2 = foot_pivot_value
	var display_height := float(display_height_value)
	return source_size.x > 0.0 and source_size.y > 0.0 \
		and source_size.is_finite() and alpha_bounds.position.is_finite() and alpha_bounds.size.is_finite() \
		and foot_pivot.is_finite() and is_finite(display_height) \
		and alpha_bounds.size.x > 0.0 and alpha_bounds.size.y > 0.0 \
		and Rect2(Vector2.ZERO, source_size).encloses(alpha_bounds) \
		and alpha_bounds.has_point(foot_pivot) \
		and display_height > 0.0


func _is_opening_home_collision_name(collider_id: StringName) -> bool:
	var name := String(collider_id)
	const PREFIX := "OpeningHome"
	if not name.begins_with(PREFIX) or name.length() <= PREFIX.length():
		return false
	for index in range(name.length()):
		var code := name.unicode_at(index)
		if not ((code >= 48 and code <= 57) or (code >= 65 and code <= 90) \
			or (code >= 97 and code <= 122) or code == 95):
			return false
	return true


func _set_home_target_position(target_id: String, anchor_id: StringName) -> bool:
	var space := _resolved_map_space()
	var found := false
	for index in range(targets.size()):
		var target: Dictionary = targets[index]
		if str(target.get("id", "")) != target_id:
			continue
		target["position"] = space.anchors[anchor_id]
		targets[index] = target
		found = true
		break
	if not found:
		return false
	var route := transfers.get_node_or_null("Route_%s" % target_id) as Node2D
	if route != null:
		route.position = space.anchors[anchor_id]
	return true


func _mount_exploration_map() -> void:
	# This is a small authored courtyard, not the old village navigation graph.
	# Avoid mounting its route lines, survey labels, and gameplay blocker bodies.
	exploration_map = null


func _should_show_opening_movement_hint() -> bool:
	# This scene has its own compact, persistent move/interaction hint in the goal
	# card; do not stack the inherited full-width tutorial footer on top of it.
	return false


func _hide_legacy_hud() -> void:
	# FRMPlayerRpgUi remains mounted by the Host bridge for contextual interaction
	# and its real Pause/Save page. Only the crowded shared-world layer is replaced.
	if is_instance_valid(hud_layer):
		hud_layer.hide()


func _build_home_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "OpeningHomeHud"
	layer.layer = 20
	add_child(layer)
	var panel := PanelContainer.new()
	panel.name = "HomeGoalPanel"
	panel.position = Vector2(8, 8)
	panel.custom_minimum_size = Vector2(206, 62)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.052, 0.043, 0.84)
	style.border_color = Color("cbb77f")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 1)
	panel.add_child(stack)
	var location := Label.new()
	location.name = "HomeLocation"
	location.text = "家门前"
	location.add_theme_font_size_override("font_size", 12)
	location.add_theme_color_override("font_color", Color("f0dca7"))
	stack.add_child(location)
	_home_objective_label = Label.new()
	_home_objective_label.name = "HomeObjective"
	_home_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_home_objective_label.max_lines_visible = 2
	_home_objective_label.add_theme_font_size_override("font_size", 10)
	_home_objective_label.add_theme_color_override("font_color", Color("f0eee2"))
	stack.add_child(_home_objective_label)
	_home_prompt_label = Label.new()
	_home_prompt_label.name = "HomePrompt"
	_home_prompt_label.text = "方向键移动 · E 互动 · Esc 暂停"
	_home_prompt_label.add_theme_font_size_override("font_size", 9)
	_home_prompt_label.add_theme_color_override("font_color", Color("d7ceb6"))
	stack.add_child(_home_prompt_label)
	_home_feedback_panel = PanelContainer.new()
	_home_feedback_panel.name = "HomeFeedbackPanel"
	_home_feedback_panel.position = Vector2(8, 62)
	_home_feedback_panel.custom_minimum_size = Vector2(250, 34)
	_home_feedback_panel.visible = false
	_home_feedback_panel.add_theme_stylebox_override("panel", style.duplicate())
	layer.add_child(_home_feedback_panel)
	_home_feedback_label = Label.new()
	_home_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_home_feedback_label.max_lines_visible = 2
	_home_feedback_label.add_theme_font_size_override("font_size", 10)
	_home_feedback_label.add_theme_color_override("font_color", Color("f0eee2"))
	_home_feedback_panel.add_child(_home_feedback_label)


func _gather_firewood() -> bool:
	# This first home slice records the existing, legal campaign material flag;
	# the old village chore's XP and inventory bundle are not part of this design.
	if campaign.has_flag("frm_gathered_firewood"):
		_show_message("柴已经放好。进屋见三叔。")
		return false
	campaign.set_flag("frm_gathered_firewood")
	_show_message("你把柴放到院边，进屋见三叔。")
	return true


func _build_yard_surface() -> void:
	var space := _resolved_map_space()
	if FRMArtSurface.mount_presentation($Layers, space.presentation_scene) != null:
		_yard_art_active = true
		print("FRM_OPENING_HOME_PRESENTATION_ACTIVE source=%s" % space.presentation_scene.resource_path)
		return
	var surface: Rect2 = space.art_surface_rects[&"yard_surface"]
	var source: FRMArtSource = space.surface_sources.get(&"yard_surface", DEFAULT_MAP_SPACE.surface_sources[&"yard_surface"])
	var texture := source.load_enabled_texture() if source != null else null
	if texture != null:
		var background := Sprite2D.new()
		background.name = "OpeningHomeYardCandidate"
		background.texture = texture
		background.position = surface.get_center()
		background.scale = Vector2.ONE * (surface.size.x / float(source.source_size.x))
		background.z_index = space.art_surface_z_indices[&"yard_surface"]
		$Layers.add_child(background)
		_yard_art_active = true
		print("FRM_OPENING_HOME_ART_TRIAL_ACTIVE sha256=%s source=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [source.sha256, source.source_size])
		return
	_build_graybox_yard()
	print("FRM_OPENING_HOME_ART_TRIAL_FALLBACK enabled=%s reason=missing_or_invalid_candidate" % (OS.get_environment("OPENING_ART_TRIAL") == "1"))


func _build_graybox_yard() -> void:
	var world_size := _resolved_map_space().world_bounds.size
	var ground := Polygon2D.new()
	ground.name = "HomeYardFallbackGround"
	ground.polygon = PackedVector2Array([Vector2.ZERO, Vector2(world_size.x, 0), world_size, Vector2(0, world_size.y)])
	ground.color = Color("78826b")
	ground.z_index = 0
	$Layers.add_child(ground)
	_add_home_polygon("YardPath", PackedVector2Array([
		Vector2(0, 510), Vector2(32, 438), Vector2(522, 252), Vector2(633, 230),
		Vector2(424, 400), Vector2(180, 576), Vector2(0, 576)
	]), Color("bea078"), 1)
	_add_home_polygon("HouseWall", PackedVector2Array([
		Vector2(HOUSE_LEFT + 10, HOUSE_TOP + 74), Vector2(HOUSE_RIGHT - 10, HOUSE_TOP + 74),
		Vector2(HOUSE_RIGHT - 10, HOUSE_FRONT), Vector2(HOUSE_LEFT + 10, HOUSE_FRONT)
	]), Color("a88763"), 2)
	_add_home_polygon("HouseRoof", PackedVector2Array([
		Vector2(HOUSE_LEFT - 14, HOUSE_TOP + 164), Vector2(HOUSE_LEFT, HOUSE_TOP + 14),
		Vector2(HOUSE_LEFT + 44, HOUSE_TOP), Vector2(HOUSE_RIGHT - 18, HOUSE_TOP),
		Vector2(HOUSE_RIGHT + 12, HOUSE_TOP + 172), Vector2(HOUSE_RIGHT - 10, HOUSE_TOP + 190),
		Vector2(HOUSE_LEFT + 10, HOUSE_TOP + 190)
	]), Color("514940"), 3)
	var firewood_position: Vector2 = _resolved_map_space().anchors[&"firewood"]
	_add_home_polygon("FirewoodFallback", PackedVector2Array([
		firewood_position + Vector2(-41, -20), firewood_position + Vector2(39, -26),
		firewood_position + Vector2(51, 17), firewood_position + Vector2(-34, 27)
	]), Color("805b3e"), 3)


func _add_home_polygon(node_name: String, points: PackedVector2Array, tint: Color, depth: int) -> void:
	var polygon := Polygon2D.new()
	polygon.name = node_name
	polygon.polygon = points
	polygon.color = tint
	polygon.z_index = depth
	$Layers.add_child(polygon)


func _build_yard_collision() -> void:
	# Rebuild only bodies generated by this map-space consumer. The resource may
	# remove or rename keys, so cleanup cannot depend on its current dictionary.
	var space := _resolved_map_space()
	for child in get_children():
		if child is StaticBody2D and child.is_in_group("frm_opening_home_map_space_collision"):
			child.free()
	for collider_id: StringName in space.collision_rects:
		var rect: Rect2 = space.collision_rects[collider_id]
		_add_opening_home_collision_rect(String(collider_id), rect)


func _add_opening_home_collision_rect(body_name: String, rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.name = body_name
	body.position = rect.get_center()
	body.collision_layer = 1
	body.collision_mask = 0
	body.add_to_group("frm_opening_home_map_space_collision")
	var collision := CollisionShape2D.new()
	collision.name = "CollisionShape2D"
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	collision.shape = rectangle
	body.add_child(collision)
	add_child(body)


func _configure_player(player: PlayerEntity) -> void:
	super._configure_player(player)
	_apply_player_art_trial(player)


func _apply_player_art_trial(player: PlayerEntity) -> void:
	if player == null or not is_instance_valid(player) or not OS.is_debug_build():
		return
	if player.get_node_or_null("OpeningAge10RearCandidate") != null:
		return
	var source: FRMArtSource = _resolved_map_space().actor_sources.get(&"hanli", DEFAULT_MAP_SPACE.actor_sources[&"hanli"])
	var texture := source.load_enabled_texture() if source != null and source.source_size == _actor_art_source_size() else null
	if texture == null:
		return
	var legacy_sprite := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if legacy_sprite == null:
		return
	_art_player = player
	_art_player_sprite = legacy_sprite
	_art_player_sprite_was_visible = legacy_sprite.visible
	var art_root := Node2D.new()
	art_root.name = "OpeningAge10RearCandidate"
	art_root.position = Vector2(0, -8)
	art_root.z_index = 2
	player.add_child(art_root)
	var sprite := Sprite2D.new()
	sprite.name = "InternalRearIdle"
	sprite.texture = texture
	sprite.centered = false
	var fit: Dictionary = _resolved_map_space().actor_fit(&"hanli")
	var alpha_bounds := Rect2i(fit.alpha_bounds)
	var foot_pivot: Vector2 = fit.foot_pivot
	var display_height := float(fit.display_height)
	var display_scale := display_height / float(alpha_bounds.size.y)
	sprite.scale = Vector2.ONE * display_scale
	sprite.position = -foot_pivot * display_scale - art_root.position
	art_root.add_child(sprite)
	_art_player_idle_sprite = sprite
	var binding := _walk_art_binding()
	var verified_walk_texture := binding.source.load_enabled_texture() if binding != null and binding.source != null else null
	var walk_frames := _make_verified_rear_walk_frames(verified_walk_texture)
	if walk_frames != null:
		var walk_sprite := AnimatedSprite2D.new()
		walk_sprite.name = "InternalRearWalk"
		walk_sprite.sprite_frames = walk_frames
		walk_sprite.animation = binding.default_animation
		walk_sprite.centered = false
		var walk_scale := display_height / float(binding.frame_size.y)
		walk_sprite.scale = Vector2.ONE * walk_scale
		walk_sprite.position = -Vector2(binding.frame_size.x * 0.5, binding.frame_size.y) * walk_scale - art_root.position
		walk_sprite.hide()
		art_root.add_child(walk_sprite)
		_art_player_walk_sprite = walk_sprite
		_art_player_walk_animation = binding.default_animation
		print("FRM_OPENING_HOME_PLAYER_WALK_TRIAL_ACTIVE sha256=%s frames=%d logical_frame=%s visible_height_world=%.1f fps=%.1f scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [
			binding.source.sha256, walk_frames.get_frame_count(binding.default_animation), binding.frame_size,
			display_height, walk_frames.get_animation_speed(binding.default_animation)
		])
	else:
		print("FRM_OPENING_HOME_PLAYER_WALK_TRIAL_FALLBACK reason=missing_hash_mismatch_or_invalid_atlas fallback=rear_idle")
	_player_art_active = true
	legacy_sprite.hide()
	print("FRM_OPENING_HOME_PLAYER_ART_TRIAL_ACTIVE sha256=%s pose=rear_idle scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % source.sha256)


func _actor_art_source_size() -> Vector2i:
	var fit: Dictionary = _resolved_map_space().actor_fit(&"hanli")
	var source_size: Vector2 = fit.source_size
	return Vector2i(roundi(source_size.x), roundi(source_size.y))


func _walk_art_binding() -> FRMArtFrames:
	return _resolved_map_space().actor_frames.get(&"hanli_walk", DEFAULT_MAP_SPACE.actor_frames[&"hanli_walk"])


func _make_verified_rear_walk_frames(verified_texture: Texture2D) -> SpriteFrames:
	var binding := _walk_art_binding()
	return binding.make_verified_frames(verified_texture) if binding != null else null


func _update_player_art_animation() -> void:
	if not _player_art_active or not is_instance_valid(_art_player_idle_sprite) \
		or not is_instance_valid(_art_player_walk_sprite) or not is_instance_valid(_art_player):
		return
	var velocity: Vector2 = _art_player.velocity
	var moving_up := velocity.y < -8.0 and absf(velocity.y) > absf(velocity.x) * 1.1
	if moving_up:
		_art_player_idle_sprite.hide()
		_art_player_walk_sprite.show()
		var animation := _art_player_walk_animation
		if _art_player_walk_sprite.animation != animation or not _art_player_walk_sprite.is_playing():
			_art_player_walk_sprite.play(animation)
		return
	_art_player_walk_sprite.hide()
	_art_player_walk_sprite.stop()
	_art_player_idle_sprite.show()


func _restore_player_trial_art() -> void:
	if is_instance_valid(_art_player):
		var art_root := _art_player.get_node_or_null("OpeningAge10RearCandidate")
		if art_root != null:
			art_root.queue_free()
	if is_instance_valid(_art_player_sprite):
		_art_player_sprite.visible = _art_player_sprite_was_visible
	_art_player = null
	_art_player_sprite = null
	_art_player_idle_sprite = null
	_art_player_walk_animation = &""
	_art_player_walk_sprite = null
	_player_art_active = false


func _build_author_note() -> void:
	if not _yard_art_active and not _player_art_active:
		return
	var layer := CanvasLayer.new()
	layer.name = "InternalArtScopeNote"
	layer.layer = 38
	add_child(layer)
	_author_note = Label.new()
	_author_note.name = "ArtScopeNotice"
	_author_note.position = Vector2(508, 8)
	_author_note.size = Vector2(124, 18)
	_author_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_author_note.text = "内部美术候选"
	_author_note.add_theme_font_size_override("font_size", 9)
	_author_note.add_theme_color_override("font_color", Color("f4eddb"))
	_author_note.add_theme_color_override("font_outline_color", Color("252722"))
	_author_note.add_theme_constant_override("outline_size", 2)
	layer.add_child(_author_note)


func _process(delta: float) -> void:
	super._process(delta)
	_update_player_art_animation()
	if is_instance_valid(_home_objective_label):
		_home_objective_label.text = _objective_copy()
	if is_instance_valid(_home_prompt_label):
		_home_prompt_label.text = _context_prompt_copy()
	_collapse_persistent_player_footer()
	if is_instance_valid(_home_feedback_panel) and _home_feedback_panel.visible:
		_home_feedback_remaining = maxf(0.0, _home_feedback_remaining - delta)
		if _home_feedback_remaining <= 0.0:
			_home_feedback_panel.hide()
	if is_instance_valid(_author_note):
		var conductor := get_node_or_null("NPSConductor") as NPSConductor
		_author_note.visible = conductor == null or not conductor.active


func _refresh_hud() -> void:
	super._refresh_hud()
	if is_instance_valid(_home_objective_label):
		_home_objective_label.text = _objective_copy()
	if is_instance_valid(_home_prompt_label):
		_home_prompt_label.text = _context_prompt_copy()
	_hide_legacy_hud()
	_collapse_persistent_player_footer()


func _collapse_persistent_player_footer() -> void:
	var player_ui := get_node_or_null("FRMPlayerRpgUi")
	if player_ui == null:
		return
	var interaction_panel := player_ui.find_child("InteractionPanel", true, false) as Control
	if interaction_panel != null:
		interaction_panel.hide()
	var journey_button := player_ui.find_child("ValleyMenuButton", true, false) as Control
	if journey_button != null:
		journey_button.hide()


func _context_prompt_copy() -> String:
	if not current_target_id.is_empty() and not current_interaction_copy.is_empty():
		var action_copy := current_interaction_action
		if action_copy.is_empty():
			action_copy = "%s 互动" % _input_action_binding("interact")
		return "%s · %s" % [current_interaction_copy, action_copy]
	return "方向键移动 · %s 互动 · Esc 暂停" % _input_action_binding("interact")


func _show_message(copy: String) -> void:
	super._show_message(copy)
	if is_instance_valid(_home_feedback_panel) and is_instance_valid(_home_feedback_label):
		_home_feedback_label.text = copy
		_home_feedback_remaining = 3.0
		_home_feedback_panel.show()


func _objective_target_id() -> String:
	if _departure_receipt_committed():
		return "leave_home"
	if campaign != null and not campaign.has_flag("frm_gathered_firewood"):
		return "gather_firewood"
	return "enter_home"


func _objective_copy() -> String:
	if _departure_receipt_committed():
		return "随三叔出发前往青牛镇。"
	if campaign != null and not campaign.has_flag("frm_gathered_firewood"):
		return "可选：放好柴，再进屋见三叔。"
	return "柴已放好，进屋见三叔。"


func _status_copy() -> String:
	if _departure_receipt_committed():
		return "随三叔出发 · Esc 暂停"
	return "%s 移动 · %s 互动 · Esc 暂停" % [
		_input_action_binding("move_up"), _input_action_binding("interact")
	]


func _target_is_ready(target_id: String) -> bool:
	if target_id == "enter_home":
		return not _departure_receipt_committed()
	if target_id == "leave_home":
		return _departure_receipt_committed()
	return super._target_is_ready(target_id)


func _route_is_open(gate: String) -> bool:
	if gate == "home_departure":
		return _departure_receipt_committed()
	return super._route_is_open(gate)


func _route_gate_copy(gate: String) -> String:
	if gate == "home_departure":
		return "先进屋见三叔，听他说明出发安排。"
	return super._route_gate_copy(gate)


func _request_departure_story() -> bool:
	if _departure_receipt_committed():
		_show_message("离家记述已保存，可以随三叔出发。")
		return false
	var conductor := get_node_or_null("NPSConductor") as NPSConductor
	var bridge := get_node_or_null("FRMCampaignHostBridge")
	if conductor == null or bridge == null or conductor.active:
		_show_message("家中演出暂不可用；当前院落与存档保持不变。")
		return false
	if not story_beat_requested.is_connected(Callable(bridge, "_on_story_beat_requested")):
		_show_message("剧情服务尚未就绪；请稍后再试。")
		return false
	story_beat_requested.emit(OPENING_EVENT_ID, map_id)
	return true

func _departure_receipt_committed() -> bool:
	return _host_story_event_committed(OPENING_EVENT_ID, OPENING_STORY_FLAG)


func _on_story_event_ended(event_id: String, outcome: String) -> void:
	super._on_story_event_ended(event_id, outcome)
	if event_id == OPENING_EVENT_ID:
		# The Host receipt, not a local completion bit, unlocks the honest endpoint.
		_refresh_hud()

