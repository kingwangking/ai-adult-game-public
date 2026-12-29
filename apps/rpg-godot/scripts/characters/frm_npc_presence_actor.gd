extends StaticBody2D
class_name FRMNPCPresenceActor

## Local, source-bounded NPC presence component. The Integrator supplies the
## active map target, chapter and player; this node owns no world or save state.

signal interaction_prompt_changed(character_id: StringName, visible: bool, copy: String)
signal interaction_requested(request: FRMCharacterDialogueRequest)
signal interaction_started(request: FRMCharacterDialogueRequest, balloon: Node)
signal interaction_rejected(request: FRMCharacterDialogueRequest, error_code: int)
signal private_topic_record_requested(request: FRMCharacterPrivateTopicRequest)
signal world_activity_reaction_presented(character_id: StringName, activity_id: StringName, reaction_text: String, remembered: bool)

const InteractionScript = preload("res://scripts/characters/frm_character_interaction.gd")
const NPC_SHEET_PATH := "res://entities/npcs/chara-forest.png"
const WEB01_TRIAL_FLAG := "FRM_EU01_ART_TRIAL"
const WEB01_TRIAL_IMAGE_SIZE := Vector2i(80, 200)
const IDLE_BREATH_PERIOD_SECONDS := 2.4
const IDLE_BREATH_AMPLITUDE := 1.25
const WORLD_REACTION_SECONDS := 3.0
const PRESENTATION_NOD_DIP := 2.0
const PRESENTATION_NOD_DIP_SECONDS := 0.12
const PRESENTATION_NOD_RETURN_SECONDS := 0.16
const PRESENTATION_PRACTICE_SHIFT := 3.0
const PRESENTATION_PRACTICE_CROUCH := 1.0
const PRESENTATION_PRACTICE_FORWARD_SECONDS := 0.12
const PRESENTATION_PRACTICE_RECENTER_SECONDS := 0.10
const PRESENTATION_PRACTICE_SETTLE_SECONDS := 0.12

@export var character_id: StringName = &""
@export var map_id: StringName = &""
@export var location_id: StringName = &""
@export_range(0, 99, 1) var source_chapter_number: int = 0
@export_range(16.0, 128.0, 1.0) var interaction_radius: float = 62.0
@export var player_path: NodePath

@onready var portrait: Sprite2D = $Portrait
@onready var nameplate: Label = $Nameplate
@onready var action_hint: Label = $ActionHint
@onready var reaction_bubble: PanelContainer = $ReactionBubble
@onready var reaction_text: Label = $ReactionBubble/ReactionText
@onready var body_shape: CollisionShape2D = $CollisionShape2D

var player: Node2D
var profile: FRMCharacterProfile
var interaction_session: FRMCharacterInteraction
var active_dialogue_balloon: Node
var last_error: Error = OK

var _presence_route: Dictionary = {}
var _presence_valid := false
var _prompt_visible := false
var _facing_direction: StringName = &"down"
var _npc_sheet: Texture2D
var _idle_breath_elapsed := 0.0
var _portrait_home_position := Vector2.ZERO
var _presentation_gesture_tween: Tween
var _world_reaction_text := ""
var _world_reaction_remaining := 0.0
var _requested_world_topics: Dictionary = {}


func _ready() -> void:
	y_sort_enabled = true
	_portrait_home_position = portrait.position
	_npc_sheet = _load_npc_sheet()
	_ensure_interaction_session()
	if not player_path.is_empty():
		player = get_node_or_null(player_path) as Node2D
	if not character_id.is_empty() and not map_id.is_empty() and not location_id.is_empty():
		configure_presence(character_id, map_id, location_id, source_chapter_number, player)
	else:
		_set_present(false)


func _process(_delta: float) -> void:
	_advance_world_reaction(_delta)
	if _presence_valid:
		_refresh_proximity()
		_advance_idle_routine(_delta)


## Bind this actor to an existing map target and source cutoff. A successful
## binding creates physical presence; all unmatched contexts fail closed.
func configure_presence(
	requested_character_id: StringName,
	requested_map_id: StringName,
	requested_location_id: StringName,
	chapter_number: int,
	player_node: Node2D = null
) -> Error:
	deactivate_presence()
	_reset_idle_routine()
	_clear_world_reaction()
	_requested_world_topics.clear()
	character_id = requested_character_id
	map_id = requested_map_id
	location_id = requested_location_id
	source_chapter_number = chapter_number
	if player_node != null:
		player = player_node
	_ensure_interaction_session()
	profile = interaction_session.load_profile(character_id)
	if profile == null:
		_presence_route = {}
		_presence_valid = false
		last_error = ERR_DOES_NOT_EXIST
		_set_present(false)
		return last_error
	_presence_route = profile.presence_route_at(map_id, location_id, source_chapter_number)
	if _presence_route.is_empty():
		_presence_valid = false
		last_error = ERR_UNAVAILABLE
		_set_present(false)
		return last_error
	interaction_session.context_map_id = map_id
	interaction_session.context_location_id = location_id
	last_error = interaction_session.prepare_interaction(character_id, source_chapter_number)
	if last_error != OK:
		_presence_valid = false
		_set_present(false)
		return last_error
	_presence_valid = true
	_set_present(true)
	# Until the uncle's identity-matched artwork is available, reuse our neutral
	# human fallback instead of presenting this human character as a forest monster.
	_npc_sheet = _create_fallback_npc_sheet() if character_id == &"frm_char_han_third_uncle" else _load_npc_sheet()
	_try_internal_web01_sheet(character_id)
	portrait.texture = null
	_set_facing_direction(StringName(_presence_route.get("facing", "down")))
	_refresh_proximity(true)
	return OK


## Retire the old dialogue context before rebinding the actor. Dialogue Manager
## retains the session object, so it must never be reused for another route.
func deactivate_presence() -> void:
	if is_instance_valid(active_dialogue_balloon):
		active_dialogue_balloon.queue_free()
	active_dialogue_balloon = null
	if interaction_session != null:
		if interaction_session.private_topic_record_requested.is_connected(_on_private_topic_record_requested):
			interaction_session.private_topic_record_requested.disconnect(_on_private_topic_record_requested)
		interaction_session.current_profile = null
	interaction_session = null
	_set_present(false)


func set_player(player_node: Node2D) -> void:
	player = player_node
	_refresh_proximity(true)


## The world Host loads and validates this private memory before it is used by
## authored dialogue conditions. The actor itself does not access Save data.
func restore_host_private_memory(state: Dictionary) -> bool:
	return interaction_session != null and interaction_session.restore_ephemeral_explore_state(state)


## React only to a static profile row for this actor's active route and source
## cutoff. The caller supplies an activity ID only; route, chapter and proximity
## always come from this mounted actor and its actual bound player. This method
## only presents authored text and sends the existing request to the Host.
func react_to_world_activity(activity_id: StringName) -> Dictionary:
	if activity_id.is_empty():
		return _reject_world_activity(ERR_INVALID_PARAMETER)
	if not is_present() or profile == null or interaction_session == null \
		or interaction_session.current_profile == null \
		or interaction_session.current_profile.character_id != character_id \
		or interaction_session.current_chapter != source_chapter_number \
		or interaction_session.context_map_id != map_id \
		or interaction_session.context_location_id != location_id:
		return _reject_world_activity(ERR_UNAVAILABLE)
	if not profile.is_available_at(source_chapter_number) \
		or profile.presence_route_at(map_id, location_id, source_chapter_number).is_empty():
		return _reject_world_activity(ERR_UNAVAILABLE)
	if not is_within_interaction_range():
		return _reject_world_activity(ERR_UNAVAILABLE)
	var reaction := profile.world_reaction_for(activity_id, map_id, location_id, source_chapter_number)
	if reaction.is_empty():
		return _reject_world_activity(ERR_UNAVAILABLE)
	var topic_id := StringName(reaction.get("topic_id", ""))
	if topic_id.is_empty() or String(topic_id) not in profile.explore_topics:
		return _reject_world_activity(ERR_INVALID_DATA)
	var topic_key := String(topic_id)
	var already_requested := _requested_world_topics.has(topic_key)
	var remembered := already_requested or interaction_session.has_explored(topic_key)
	var copy := String(reaction.get("repeat_text" if remembered else "text", "")).strip_edges()
	if copy.is_empty():
		return _reject_world_activity(ERR_INVALID_DATA)
	var memory_requested := not remembered
	if memory_requested:
		_requested_world_topics[topic_key] = true
		private_topic_record_requested.emit(FRMCharacterPrivateTopicRequest.new(
			character_id, topic_id, source_chapter_number, map_id, location_id))
	_world_reaction_text = copy
	_world_reaction_remaining = WORLD_REACTION_SECONDS
	_refresh_proximity()
	_play_presentation_gesture(StringName(reaction.get("presentation_gesture", "")))
	world_activity_reaction_presented.emit(character_id, activity_id, copy, remembered)
	last_error = OK
	return {
		"accepted": true,
		"activity_id": activity_id,
		"topic_id": topic_id,
		"text": copy,
		"remembered": remembered,
		"memory_requested": memory_requested,
	}


func _reject_world_activity(error_code: Error) -> Dictionary:
	last_error = error_code
	return {"accepted": false, "error": error_code}


func _advance_world_reaction(delta: float) -> void:
	if _world_reaction_remaining <= 0.0:
		return
	_world_reaction_remaining = maxf(0.0, _world_reaction_remaining - maxf(delta, 0.0))
	if _world_reaction_remaining == 0.0:
		_clear_world_reaction()
		_refresh_proximity()


func _clear_world_reaction() -> void:
	_stop_presentation_gesture()
	_world_reaction_text = ""
	_world_reaction_remaining = 0.0
	if is_instance_valid(reaction_text):
		reaction_text.text = ""
	if is_instance_valid(reaction_bubble):
		reaction_bubble.visible = false


func is_present() -> bool:
	return _presence_valid and visible


## A quiet idle breath adds life to a situated actor without moving its
## collision body, changing the authored route, or inventing a new action.
func _advance_idle_routine(delta: float) -> void:
	if not is_instance_valid(portrait):
		return
	if is_instance_valid(_presentation_gesture_tween) and _presentation_gesture_tween.is_running():
		return
	var dialogue_open := is_instance_valid(active_dialogue_balloon) and active_dialogue_balloon.is_inside_tree()
	if not _presence_valid or dialogue_open:
		_reset_idle_routine()
		return
	_idle_breath_elapsed = fposmod(_idle_breath_elapsed + maxf(delta, 0.0), IDLE_BREATH_PERIOD_SECONDS)
	var phase := _idle_breath_elapsed / IDLE_BREATH_PERIOD_SECONDS * TAU
	var vertical_offset := roundf(sin(phase) * IDLE_BREATH_AMPLITUDE)
	portrait.position = _portrait_home_position + Vector2(0.0, vertical_offset)


## Authored presentation metadata may add a brief gesture to an accepted world
## reaction or opened dialogue. It never changes the Host activity result.
func _play_presentation_gesture(gesture: StringName) -> void:
	if gesture not in [&"nod", &"practice"] or not is_instance_valid(portrait):
		return
	_stop_presentation_gesture()
	_reset_idle_routine()
	_presentation_gesture_tween = create_tween()
	match gesture:
		&"nod":
			_presentation_gesture_tween.tween_property(
				portrait, "position:y", _portrait_home_position.y + PRESENTATION_NOD_DIP,
				PRESENTATION_NOD_DIP_SECONDS
			).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_presentation_gesture_tween.tween_property(
				portrait, "position:y", _portrait_home_position.y,
				PRESENTATION_NOD_RETURN_SECONDS
			).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		&"practice":
			var forward := -PRESENTATION_PRACTICE_SHIFT if _facing_direction == &"left" else PRESENTATION_PRACTICE_SHIFT
			_presentation_gesture_tween.tween_property(
				portrait, "position",
				_portrait_home_position + Vector2(forward, PRESENTATION_PRACTICE_CROUCH),
				PRESENTATION_PRACTICE_FORWARD_SECONDS
			).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_presentation_gesture_tween.tween_property(
				portrait, "position",
				_portrait_home_position + Vector2(-forward * 0.5, 0.0),
				PRESENTATION_PRACTICE_RECENTER_SECONDS
			).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_presentation_gesture_tween.tween_property(
				portrait, "position", _portrait_home_position,
				PRESENTATION_PRACTICE_SETTLE_SECONDS
			).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _stop_presentation_gesture() -> void:
	if is_instance_valid(_presentation_gesture_tween) and _presentation_gesture_tween.is_running():
		_presentation_gesture_tween.kill()
	_presentation_gesture_tween = null
	if is_instance_valid(portrait):
		portrait.position = _portrait_home_position


func _reset_idle_routine() -> void:
	_idle_breath_elapsed = 0.0
	if is_instance_valid(portrait):
		portrait.position = _portrait_home_position


func is_within_interaction_range() -> bool:
	return is_present() and is_instance_valid(player) \
		and global_position.distance_to(player.global_position) <= interaction_radius


func interaction_prompt_copy() -> String:
	if not is_within_interaction_range():
		return ""
	var binding := "未绑定"
	if InputMap.has_action("character_talk"):
		for event: InputEvent in InputMap.action_get_events("character_talk"):
			if event is InputEventKey:
				var key := event as InputEventKey
				var code := key.physical_keycode if key.physical_keycode != 0 else key.keycode
				if code != 0:
					binding = OS.get_keycode_string(code)
					break
			elif event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventMouseButton:
				binding = event.as_text()
	return "%s · %s 对话" % [profile.display_name, binding]


## Call from the shared input/router for the nearby actor's talk action.
## The local authored Dialogue Manager balloon opens; typed signals let the
## Integrator observe or replace the handoff without adding world writes here.
func request_interaction() -> Error:
	_stop_presentation_gesture()
	var request := FRMCharacterDialogueRequest.new(character_id, map_id, location_id, source_chapter_number)
	if not is_within_interaction_range():
		last_error = ERR_UNAVAILABLE
		interaction_rejected.emit(request, last_error)
		return last_error
	interaction_session.context_map_id = map_id
	interaction_session.context_location_id = location_id
	last_error = interaction_session.prepare_interaction(character_id, source_chapter_number)
	if last_error != OK:
		interaction_rejected.emit(request, last_error)
		return last_error
	interaction_requested.emit(request)
	active_dialogue_balloon = interaction_session.start_dialogue(character_id, source_chapter_number)
	if active_dialogue_balloon == null:
		last_error = interaction_session.last_error
		interaction_rejected.emit(request, last_error)
		return last_error
	last_error = OK
	_play_presentation_gesture(StringName(_presence_route.get("presentation_gesture", "")))
	interaction_started.emit(request, active_dialogue_balloon)
	return OK


func _ensure_interaction_session() -> void:
	if interaction_session != null:
		return
	interaction_session = InteractionScript.new()
	interaction_session.ephemeral_only = true
	interaction_session.private_topic_record_requested.connect(_on_private_topic_record_requested)


func _set_present(present: bool) -> void:
	_presence_valid = present
	visible = present
	if not present:
		_reset_idle_routine()
		_clear_world_reaction()
	if is_instance_valid(body_shape):
		body_shape.disabled = not present
	if is_instance_valid(nameplate):
		nameplate.text = profile.display_name if present and profile != null else ""
	if is_instance_valid(action_hint):
		action_hint.visible = false
	var was_prompt_visible := _prompt_visible
	_prompt_visible = false
	if was_prompt_visible:
		interaction_prompt_changed.emit(character_id, false, "")


func _refresh_proximity(force_signal: bool = false) -> void:
	var nearby := is_within_interaction_range()
	if not nearby and _world_reaction_remaining > 0.0:
		_clear_world_reaction()
	if is_instance_valid(action_hint):
		var showing_reaction := nearby and _world_reaction_remaining > 0.0 and not _world_reaction_text.is_empty()
		action_hint.visible = nearby and not showing_reaction
		if nearby and not showing_reaction:
			action_hint.text = interaction_prompt_copy()
	if is_instance_valid(reaction_text):
		reaction_text.text = _world_reaction_text if nearby and _world_reaction_remaining > 0.0 else ""
	if is_instance_valid(reaction_bubble):
		reaction_bubble.visible = nearby and _world_reaction_remaining > 0.0 and not _world_reaction_text.is_empty()
	if nearby:
		_face_player()
	if force_signal or nearby != _prompt_visible:
		_prompt_visible = nearby
		interaction_prompt_changed.emit(character_id, nearby, interaction_prompt_copy())


func _face_player() -> void:
	if not is_instance_valid(player):
		return
	var direction := global_position.direction_to(player.global_position)
	if absf(direction.x) > absf(direction.y):
		_set_facing_direction(&"right" if direction.x > 0.0 else &"left")
	else:
		_set_facing_direction(&"down" if direction.y > 0.0 else &"up")


func _set_facing_direction(direction: StringName) -> void:
	if direction not in [&"down", &"left", &"right", &"up"]:
		direction = &"down"
	if _npc_sheet == null:
		_npc_sheet = _load_npc_sheet()
	if _facing_direction == direction and portrait.texture != null:
		return
	_facing_direction = direction
	var rows := {&"down": 0, &"left": 1, &"right": 2, &"up": 3}
	var frame := AtlasTexture.new()
	frame.atlas = _npc_sheet
	frame.region = Rect2(40, int(rows[direction]) * 50, 40, 50)
	portrait.texture = frame


## Load imported artwork at runtime, after Godot's editor import pass. A small
## generated sprite sheet keeps the actor visible if the source art is absent.
func _load_npc_sheet(resource_path: String = NPC_SHEET_PATH) -> Texture2D:
	if ResourceLoader.exists(resource_path, "Texture2D"):
		var loaded := ResourceLoader.load(resource_path) as Texture2D
		if loaded != null and loaded.get_width() >= 80 and loaded.get_height() >= 200:
			return loaded
	return _create_fallback_npc_sheet()

func _try_internal_web01_sheet(requested_character_id: StringName) -> void:
	if OS.get_environment(WEB01_TRIAL_FLAG) != "1":
		return
	var file_name := ""
	var expected_sha := ""
	match requested_character_id:
		&"frm_char_mo_dafu":
			file_name = "g08_gp_web01_mo_dafu_npc_80x200.png"
			expected_sha = "47f164fa2d5f7b4477cca1b7d0e6a330301dcb28b1b1c5c8ae10166c82f4f687"
		&"frm_char_zhang_tie":
			file_name = "g08_gp_web01_zhang_tie_npc_80x200.png"
			expected_sha = "9ac726256267d787012e934787edbab5d59ed474048a84e7e62c6e82ddedc87d"
		_:
			return
	var candidate_path := "res://internal_art/web01/" + file_name
	if not FileAccess.file_exists(candidate_path):
		candidate_path = OS.get_executable_path().get_base_dir().path_join("internal_art/web01/" + file_name)
	if not FileAccess.file_exists(candidate_path):
		return
	if FileAccess.get_sha256(candidate_path).to_lower() != expected_sha:
		push_warning("WEB01 NPC art trial SHA mismatch; keeping the existing sprite")
		return
	var candidate_image := Image.new()
	if candidate_image.load(candidate_path) != OK or candidate_image.get_size() != WEB01_TRIAL_IMAGE_SIZE:
		push_warning("WEB01 NPC art trial decode or dimensions failed; keeping the existing sprite")
		return
	_npc_sheet = ImageTexture.create_from_image(candidate_image)
	print("FRM_WEB01_NPC_ART_TRIAL_ACTIVE character_id=%s sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % [requested_character_id, expected_sha])


func _create_fallback_npc_sheet() -> Texture2D:
	var image := Image.create(80, 200, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var hair := Color(0.16, 0.14, 0.14)
	var skin := Color(0.78, 0.61, 0.43)
	var robe := Color(0.31, 0.43, 0.50)
	var robe_light := Color(0.53, 0.61, 0.60)
	var belt := Color(0.66, 0.48, 0.27)
	for row in range(4):
		var y := row * 50
		image.fill_rect(Rect2i(52, y + 4, 16, 7), hair)
		image.fill_rect(Rect2i(54, y + 9, 12, 10), skin)
		image.fill_rect(Rect2i(52, y + 17, 16, 4), hair)
		image.fill_rect(Rect2i(48, y + 21, 24, 18), robe)
		image.fill_rect(Rect2i(45, y + 23, 6, 14), robe_light)
		image.fill_rect(Rect2i(69, y + 23, 6, 14), robe_light)
		image.fill_rect(Rect2i(48, y + 34, 24, 3), belt)
		image.fill_rect(Rect2i(51, y + 38, 8, 10), hair)
		image.fill_rect(Rect2i(61, y + 38, 8, 10), hair)
	return ImageTexture.create_from_image(image)


func _on_private_topic_record_requested(request: FRMCharacterPrivateTopicRequest) -> void:
	private_topic_record_requested.emit(request)
