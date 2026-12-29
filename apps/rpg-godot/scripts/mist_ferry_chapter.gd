extends Level
## W1 playable wrapper around the inherited RPG playground and its real systems.

const START_SCREEN := "res://scenes/menus/start_screen.tscn"
const EVENT_ID := "mist_ferry_entrance"
const ACTIVATION_ID := "mist_ferry_entrance"
const QUEST_ID := "mist_ferry_intro"
const NPC_ID := "lin_tinglan"
const STAGE_PATHS := [
	"res://scenes/nps/letter_stage.tscn",
	"res://scenes/nps/music_stage.tscn",
	"res://scenes/nps/comic_stage.tscn",
	"res://scenes/nps/motion_stage.tscn",
	"res://scenes/nps/choice_stage.tscn"
]

@onready var conductor: NPSConductor = $NPSConductor
@onready var story_trigger: Area2D = $StoryTrigger
@onready var enemy: Node2D = get_node_or_null("Entities/Enemy1") as Node2D

var objective_label: Label
var status_label: Label
var message_label: Label
var hud_layer: CanvasLayer
var refresh_elapsed := 0.0
var shown_combat_clear := false
var enemy_defeated_confirmed := false

func _enter_tree() -> void:
	# Demo exits load the unwrapped playground and discard this chapter's HUD/story.
	for demo_path in ["Transfers", "Events/exit-door"]:
		var demo_exit := get_node_or_null(demo_path)
		if demo_exit != null:
			demo_exit.get_parent().remove_child(demo_exit)
			demo_exit.free()
	# The inherited demo patrol crosses a chasm from this chapter's new-game spawn.
	# Replace it before children enter the tree with the same mature enemy/hurtbox,
	# tuned as a short first-play encounter.
	var entities: Node2D = get_node_or_null("Entities") as Node2D
	if entities == null:
		return
	var inherited_patrol: Node2D = entities.get_node_or_null("Enemy1") as Node2D
	if inherited_patrol != null:
		entities.remove_child(inherited_patrol)
		inherited_patrol.free()
	if _quest_complete():
		return
	var encounter_scene: PackedScene = load("res://entities/enemies/enemy.tscn") as PackedScene
	if encounter_scene == null:
		push_error("W1 encounter enemy scene is unavailable")
		return
	var encounter: Node2D = encounter_scene.instantiate() as Node2D
	encounter.name = "Enemy1"
	encounter.position = Vector2(110, 144)
	var health: HealthController = encounter.get_node_or_null("HealthController") as HealthController
	if health != null:
		health.max_hp = 3
	entities.add_child(encounter)

func _ready() -> void:
	# This chapter replaces the inherited demo dialogue with the authored story route.
	# The template NPC polls its interaction action independently of _unhandled_input.
	# Leaving that state machine alive lets one E press start the tutorial dialogue as
	# well as the chapter trigger, so remove the template interaction route entirely.
	var original_dialogue := get_node_or_null("Entities/NPC/StateMachine") as StateMachine
	if original_dialogue != null:
		original_dialogue.queue_free()
	story_trigger.interacted.connect(_on_story_interacted)
	conductor.started.connect(_on_story_started)
	conductor.ended.connect(_on_story_ended)
	conductor.host_resolution.connect(_on_host_resolution)
	var encounter_health := _enemy_health_controller()
	if encounter_health != null:
		enemy_defeated_confirmed = encounter_health.hp <= 0
		encounter_health.hp_changed.connect(_on_encounter_hp_changed)
	_build_hud()
	_refresh_hud()
	if _quest_complete():
		_show_message("信已送达。按 E 可重看林听澜的回应；重看不会再次发放奖励。")
	elif _enemy_health_controller() == null:
		_show_message("遭遇资源异常，当前剧情不会结算。请检查本地资源后重新进入。")
	else:
		_show_message("先用方向键靠近并面向右侧妖物，按 A 攻击；击退后前往左上方绿色衣服的林听澜（27 岁）按 E 交谈。")

func _process(delta: float) -> void:
	refresh_elapsed += delta
	if refresh_elapsed >= 0.25:
		refresh_elapsed = 0.0
		_refresh_hud()
		if _enemy_defeated() and not shown_combat_clear and not _quest_complete():
			shown_combat_clear = true
			_show_message("妖物已击退。靠近左上方绿色衣服的林听澜，按 E 查看无字信。")

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.name = "ChapterHUD"
	hud_layer.layer = 20
	add_child(hud_layer)
	var screen := Control.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_layer.add_child(screen)

	var panel := PanelContainer.new()
	panel.position = Vector2(8, 8)
	panel.custom_minimum_size = Vector2(308, 100)
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.055, 0.075, 0.91), Color(0.68, 0.55, 0.34, 0.92)))
	screen.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	panel.add_child(column)
	var title := _label("霁雨渡 · 无字的信", 18, Color(0.96, 0.85, 0.63))
	column.add_child(title)
	objective_label = _label("", 13, Color(0.91, 0.93, 0.92))
	objective_label.name = "Objective"
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(objective_label)
	status_label = _label("", 12, Color(0.72, 0.86, 0.83))
	status_label.name = "Status"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status_label)

	var actions := VBoxContainer.new()
	actions.position = Vector2(442, 8)
	actions.custom_minimum_size = Vector2(190, 78)
	screen.add_child(actions)
	var controls := _label("方向键移动\n朝向敌人并靠近后按 A 攻击\n靠近林听澜按 E 互动", 13, Color(0.95, 0.92, 0.82))
	controls.name = "ChapterControls"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	actions.add_child(controls)
	var save_button := Button.new()
	save_button.text = "保存进度"
	save_button.custom_minimum_size = Vector2(184, 30)
	save_button.pressed.connect(_save_progress)
	actions.add_child(save_button)
	var leave_button := Button.new()
	leave_button.text = "保存并回标题"
	leave_button.custom_minimum_size = Vector2(184, 30)
	leave_button.pressed.connect(_save_and_leave)
	actions.add_child(leave_button)

	var toast := PanelContainer.new()
	toast.anchor_left = 0.0
	toast.anchor_top = 1.0
	toast.anchor_right = 1.0
	toast.anchor_bottom = 1.0
	toast.offset_left = 8
	toast.offset_top = -56
	toast.offset_right = -8
	toast.offset_bottom = -8
	toast.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.055, 0.075, 0.89), Color(0.34, 0.48, 0.47, 0.9)))
	screen.add_child(toast)
	message_label = _label("", 13, Color(0.95, 0.93, 0.86))
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast.add_child(message_label)

func _label(copy: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = copy
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label

func _panel_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	return style

func _refresh_hud() -> void:
	if not is_instance_valid(objective_label):
		return
	var player: PlayerEntity = Globals.get_player(1)
	var player_data: DataPlayer = DataManager.get_player_data(1)
	var hp_text := "生命：%d" % player.health_controller.hp if player != null else "生命：…"
	var experience := player_data.experience if player_data != null else 0
	var item_quantity := _seal_quantity(player_data)
	if _quest_complete():
		objective_label.text = "主线已完成：无字信的线索已交付。\n林听澜（27 岁）回应已记在个人剧情。"
		status_label.text = "%s  ·  经验 %d  ·  旧钟朱印 ×%d" % [hp_text, experience, item_quantity]
	else:
		var enemy_health := _enemy_health_text()
		var next_step := _story_target_hint() if _enemy_defeated() else "然后靠近林听澜按 E 交谈。"
		objective_label.text = "击退巡夜妖物：%s\n%s" % [enemy_health, next_step]
		status_label.text = "%s  ·  经验 %d  ·  旧钟朱印 ×%d" % [hp_text, experience, item_quantity]

func _story_target_hint() -> String:
	var player: PlayerEntity = Globals.get_player(1)
	if player == null or not is_instance_valid(story_trigger):
		return "前往林听澜处按 E 交谈。"
	var offset := story_trigger.global_position - player.global_position
	if offset.length() <= 42.0:
		return "林听澜就在附近：按 E 交谈。"
	var direction := ""
	if absf(offset.y) > 12.0:
		direction += "↑" if offset.y < 0.0 else "↓"
	if absf(offset.x) > 12.0:
		direction += "←" if offset.x < 0.0 else "→"
	return "沿 %s 前往林听澜，再按 E 交谈。" % direction

func _enemy_health_text() -> String:
	var health := _enemy_health_controller()
	if health == null:
		return "状态异常，无法推进"
	if health.hp <= 0:
		return "已击退"
	return "%d/%d 生命" % [health.hp, health.max_hp]

func _enemy_health_controller() -> HealthController:
	if not is_instance_valid(enemy) or not enemy.is_inside_tree():
		return null
	var health := enemy.get_node_or_null("HealthController") as HealthController
	if health == null or health.max_hp <= 0:
		return null
	return health

func _enemy_defeated() -> bool:
	if _quest_complete() or enemy_defeated_confirmed:
		return true
	var health := _enemy_health_controller()
	return health != null and health.hp <= 0

func _on_encounter_hp_changed(value: int) -> void:
	if value <= 0:
		enemy_defeated_confirmed = true

func _quest_complete() -> bool:
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null or owner.game_data == null:
		return false
	return owner.game_data.quest_state.get(QUEST_ID, {}).get("status", "") == "completed"

func _seal_quantity(player_data: DataPlayer) -> int:
	if player_data == null:
		return 0
	for content: ContentItem in player_data.inventory:
		if content.item != null and content.item.resource_path == "res://items/quest/old_seal.tres":
			return content.quantity
	return 0

func _on_story_interacted() -> void:
	if conductor.active:
		return
	if not _quest_complete() and not _enemy_defeated():
		if _enemy_health_controller() == null:
			_show_message("遭遇资源异常：缺少有效敌人或生命组件，剧情不会推进或发奖。")
			return
		_show_message("林听澜望向巡夜妖物：先用 A 攻击击退它，再来查看信。")
		return
	var stages: Array[PackedScene] = []
	for path: String in STAGE_PATHS:
		var stage: PackedScene = load(path) as PackedScene
		if stage == null:
			_show_message("剧情资源暂不可用：%s" % path.get_file())
			return
		stages.append(stage)
	var started := false
	if _quest_complete():
		started = conductor.replay_host_presentation(ACTIVATION_ID, stages)
		if started:
			_show_message("回看已完成的信件剧情。此次为只读回放，不会重复发奖。")
	else:
		started = conductor.begin_catalog_presentation(ACTIVATION_ID, EVENT_ID, stages)
		if started:
			_show_message("请查看朱印并选择回应；剧情结算后会回到这张地图。")
	if not started:
		_show_message("剧情暂未开始。请检查存档状态或稍后重试。")

func _on_story_ended(_event_id: String, outcome: String) -> void:
	hud_layer.visible = true
	if outcome == "completed" and _quest_complete():
		var response: String = str(DataManager.get_file_data().game_data.npc_personal_state.get(NPC_ID, {}).get("last_response", ""))
		_show_message("剧情已结算：经验 +25，获得旧钟朱印，主线完成。%s" % _response_copy(response))
	elif outcome == "replayed":
		_show_message("回看结束。存档中的经验、任务和道具未发生变化。")
	elif outcome in ["aborted", "failed"]:
		_show_message("剧情已中止；没有提交未完成的剧情奖励。靠近林听澜可重新开始。")
	_refresh_hud()

func _on_story_started(_event_id: String) -> void:
	hud_layer.visible = false

func _response_copy(response: String) -> String:
	match response:
		"ask": return "林听澜答应再查信件来历。"
		"keep": return "林听澜同意由你暂时保管旧信。"
		"silent": return "林听澜记下你的沉默，暂不追问。"
		_: return "林听澜记下了你的选择。"

func _on_host_resolution(result: Dictionary) -> void:
	if not result.get("ok", false):
		_show_message("剧情结算暂未完成（%s）。请按舞台提示检查线索或重试。" % str(result.get("code", "unknown")))

func _show_message(copy: String) -> void:
	if is_instance_valid(message_label):
		message_label.text = copy

func _save_progress() -> void:
	var result: Error = DataManager.save_game()
	if result == OK:
		_show_message("进度已写入原生存档。可继续探索，或保存并回到标题后选择“继续”。")
	else:
		_show_message("保存失败（%s）。当前仍在本地图，可检查存储空间后重试。" % error_string(result))

func _save_and_leave() -> void:
	var result: Error = DataManager.save_game()
	if result != OK:
		_show_message("保存失败（%s）。仍留在本地图，进度未离开当前游戏；请检查存储空间后重试。" % error_string(result))
		return
	SceneManager.swap_scenes(START_SCREEN, get_tree().root, self, Const.TRANSITION.FADE_TO_BLACK)
