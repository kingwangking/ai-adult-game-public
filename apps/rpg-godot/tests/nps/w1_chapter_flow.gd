extends Node
## Checks the normal title route, wrapped playground flow, actual Host settlement,
## player-visible quest UI, native SaveFileManager restore and read-only replay.
var passed := 0
var failed: Array[String] = []
var endings: Array[String] = []
var checkpoint_results: Array[Dictionary] = []

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("W1_PASS ", label)
	else:
		failed.append(label)
		push_error("W1_FAIL " + label)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://g07-w1-chapter-flow.tres"
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	var menu_source := FileAccess.get_file_as_string("res://scenes/menus/start_screen.tscn")
	check("legacy W1 fixture remains loadable while normal New Game starts Han Li's campaign",
		menu_source.contains("start_level = \"res://scenes/levels/frm_han_village.tscn\"")
		and ResourceLoader.exists("res://scenes/levels/mist_ferry_chapter.tscn"))
	var manager: Node = get_tree().root.get_node("DataManager")
	manager.call("reset_file_data")
	var owner: SaveFileManager = manager.call("get_file_data")
	owner.game_data = DataGame.new()
	var chapter = load("res://scenes/levels/mist_ferry_chapter.tscn").instantiate()
	var spawn_position: Vector2 = chapter.get_node("Entities/P1").position
	var trigger_position: Vector2 = chapter.get_node("StoryTrigger").position
	check("new-game start overrides the inherited off-map spawn and starts near the story trigger",
		spawn_position == Vector2(70, 144) and spawn_position.distance_to(trigger_position) <= 42.0)
	get_tree().root.add_child(chapter)
	for _frame in range(8):
		await get_tree().physics_frame
	check("chapter keeps original RPG player, enemy, and camera",
		chapter.get_node_or_null("Entities/Player") != null
		and chapter.get_node_or_null("GameCamera2D") != null)
	check("chapter presents the real enemy and world interaction trigger",
		chapter.get_node_or_null("Entities/Enemy1/HealthController") != null
		and chapter.get_node_or_null("StoryTrigger") is Area2D
		and chapter.get_node_or_null("StoryTrigger/Prompt") is Label)
	var enemy = chapter.get_node("Entities/Enemy1")
	var enemy_health: HealthController = enemy.get_node("HealthController")
	check("W1 challenge is visible from spawn and tuned for a short real-combat encounter",
		enemy.global_position == Vector2(110, 144)
		and enemy_health.max_hp == 3
		and enemy.get_node_or_null("ActionStates") == null)
	check("chapter removes the inherited citizen tutorial interaction",
		chapter.get_node_or_null("Entities/NPC/StateMachine") == null)
	check("chapter HUD explains controls and quest before play",
		chapter.find_child("ChapterHUD", true, false) != null)
	var controls_label: Label = chapter.find_child("ChapterControls", true, false) as Label
	check("first-play combat guidance explicitly says to face and approach the enemy before A",
		controls_label != null and controls_label.text.contains("朝向敌人并靠近后按 A 攻击")
		and chapter.message_label.text.contains("面向右侧妖物")
		and chapter.message_label.text.contains("按 A 攻击"))
	var trigger = chapter.get_node("StoryTrigger")
	var conductor = chapter.get_node("NPSConductor")
	conductor.ended.connect(func(_id: String, outcome: String) -> void: endings.append(outcome))
	conductor.checkpoint_receipt.connect(func(_id: String, receipt: Dictionary) -> void: checkpoint_results.append(receipt.duplicate(true)))
	var players := get_tree().get_nodes_in_group("player")
	check("real player spawned for area-trigger validation", not players.is_empty())
	if not players.is_empty():
		var player := players[0] as PlayerEntity
		check("new-game player appears at the authored chapter start with input enabled",
			player.global_position == spawn_position and player.input_enabled)
		var position_before_move := player.global_position
		Input.action_press("move_right")
		for _frame in range(8):
			await get_tree().physics_frame
		Input.action_release("move_right")
		check("real RPG player responds to move_right in the chapter",
			player.global_position.x > position_before_move.x + 1.0
			and player.facing == Vector2.RIGHT)
		Input.action_press("move_left")
		for _frame in range(100):
			await get_tree().physics_frame
		Input.action_release("move_left")
		check("walking toward the inherited west exit keeps the player in the W1 chapter",
			is_instance_valid(chapter) and chapter.is_inside_tree()
			and get_tree().root.get_node("Globals").get_current_level() == chapter)
		player.global_position = spawn_position
		player.velocity = Vector2.ZERO
	if not players.is_empty():
		(players[0] as Node2D).global_position = trigger.global_position
	for _frame in range(2):
		await get_tree().physics_frame
	check("NPC Area2D detects the original player body", trigger.player_in_range)
	var interact_key := InputEventAction.new()
	interact_key.action = "interact"
	interact_key.pressed = true
	var authored_enemy: Node2D = chapter.enemy
	chapter.enemy = null
	trigger._unhandled_input(interact_key)
	check("missing encounter fails closed and does not activate story or rewards",
		not chapter._enemy_defeated() and not conductor.active and owner.nps_activations.is_empty())
	var malformed_enemy := Node2D.new()
	malformed_enemy.name = "MalformedTestEnemy"
	chapter.get_node("Entities").add_child(malformed_enemy)
	chapter.enemy = malformed_enemy
	trigger._unhandled_input(interact_key)
	check("missing HealthController fails closed and does not activate story or rewards",
		not chapter._enemy_defeated() and not conductor.active and owner.nps_activations.is_empty())
	var malformed_health := HealthController.new()
	malformed_health.max_hp = 0
	malformed_enemy.add_child(malformed_health)
	trigger._unhandled_input(interact_key)
	check("invalid zero-max HealthController fails closed and does not activate story or rewards",
		not chapter._enemy_defeated() and not conductor.active and owner.nps_activations.is_empty())
	chapter.enemy = authored_enemy
	malformed_enemy.queue_free()
	trigger._unhandled_input(interact_key)
	check("story gate refuses the event until the real RPG enemy is defeated",
		not conductor.active and owner.nps_activations.is_empty())
	var combat_player := players[0] as PlayerEntity
	combat_player.global_position = enemy.global_position + Vector2(-40, 0)
	combat_player.facing = Vector2.RIGHT
	for _frame in range(3):
		await get_tree().physics_frame
	check("player can stand inside melee range of the W1 encounter without taking contact damage",
		combat_player.global_position.distance_to(enemy.global_position) <= 50.0
		and combat_player.health_controller.hp == 20)
	var combat_hp: Array[int] = [enemy_health.hp]
	enemy_health.hp_changed.connect(func(value: int) -> void: combat_hp[0] = value)
	for attack_index in range(3):
		var attack_down := InputEventKey.new()
		attack_down.physical_keycode = KEY_A
		attack_down.keycode = KEY_A
		attack_down.pressed = true
		Input.parse_input_event(attack_down)
		for _frame in range(6):
			await get_tree().physics_frame
		var attack_up := InputEventKey.new()
		attack_up.physical_keycode = KEY_A
		attack_up.keycode = KEY_A
		attack_up.pressed = false
		Input.parse_input_event(attack_up)
		for _frame in range(34):
			await get_tree().physics_frame
		if combat_hp[0] == 0:
			break
	check("physical RPG attack input lands repeated melee hits and defeats the tuned encounter",
		combat_hp[0] == 0)
	combat_player.global_position = trigger.global_position + Vector2(120.0, 60.0)
	chapter.call("_refresh_hud")
	var chapter_objective: Label = chapter.find_child("Objective", true, false) as Label
	check("post-combat objective points toward Lin Tinglan from the far side of the encounter",
		chapter_objective != null and chapter_objective.text.contains("↑←")
		and chapter_objective.text.contains("林听澜"))
	combat_player.global_position = trigger.global_position
	chapter.call("_refresh_hud")
	check("post-combat objective changes to a nearby interaction prompt",
		chapter_objective != null and chapter_objective.text.contains("就在附近")
		and chapter_objective.text.contains("按 E 交谈"))
	for _frame in range(2):
		await get_tree().physics_frame
	trigger._unhandled_input(interact_key)
	check("world trigger starts the approved five-stage story after challenge",
		conductor.active and conductor.stage_index == 0 and get_tree().paused)
	conductor.current.get_node("Inspect").pressed.emit()
	check("player inspection is recorded as the required Host checkpoint",
		checkpoint_results.size() == 1 and checkpoint_results[0].get("code") == "applied")
	for _stage in range(4):
		var outgoing_stage_index: int = conductor.stage_index
		var outgoing_music: AudioStreamPlayer = conductor.current.get_node_or_null("Sound") as AudioStreamPlayer
		if outgoing_stage_index == 1:
			check("normal story music is routed through the adjustable Music bus", outgoing_music != null
				and outgoing_music.bus == "Music" and AudioServer.get_bus_index(outgoing_music.bus) >= 0
				and outgoing_music.playing)
			await get_tree().create_timer(0.4, true, false, true).timeout
			check("normal story music fades in to its authored mix level", outgoing_music != null
				and absf(outgoing_music.volume_db - -10.0) <= 0.05)
			conductor.current.get_node("Pause").pressed.emit()
			var music_position_at_pause := outgoing_music.get_playback_position() if outgoing_music != null else -1.0
			check("pausing the normal music Stage suspends its stream at the current position", conductor.current.state == "paused"
				and outgoing_music != null and outgoing_music.stream_paused and music_position_at_pause >= 0.0)
			await get_tree().create_timer(0.08, true, false, true).timeout
			check("music playback position stays fixed while paused", outgoing_music != null
				and absf(outgoing_music.get_playback_position() - music_position_at_pause) <= 0.02)
			conductor.current.get_node("Pause").pressed.emit()
			await get_tree().create_timer(0.4, true, false, true).timeout
			check("resuming the music Stage restores playback through the same Music bus", conductor.current.state == "playing"
				and outgoing_music != null and outgoing_music.playing and not outgoing_music.stream_paused
				and absf(outgoing_music.volume_db - -10.0) <= 0.05)
		conductor.current.get_node("Next").pressed.emit()
		if outgoing_stage_index == 1:
			for _frame in range(4):
				await get_tree().process_frame
			check("music remains active but fades down before the following Stage starts",
				outgoing_music != null and outgoing_music.playing and outgoing_music.volume_db < -10.0
				and outgoing_music.volume_db > -60.0)
		var handoff_deadline := Time.get_ticks_msec() + 5000
		while conductor.active and conductor.stage_index == outgoing_stage_index and Time.get_ticks_msec() < handoff_deadline:
			await get_tree().process_frame
		check("Stage handoff advances after its audio transition", conductor.active and conductor.stage_index == outgoing_stage_index + 1)
		if outgoing_stage_index == 1:
			check("music stops before the next media Stage starts", not is_instance_valid(outgoing_music) or not outgoing_music.playing)
	check("music, comic, and motion stages lead to a real personal response choice",
		conductor.stage_index == 4 and conductor.current.get_node_or_null("Ask") != null)
	conductor.current.get_node("Ask").pressed.emit()
	for _frame in range(4):
		await get_tree().process_frame
	check("original RPG map resumes after Host commit",
		not conductor.active and not get_tree().paused and is_instance_valid(chapter) and chapter.is_inside_tree())
	owner = manager.call("get_file_data")
	check("one real XP, item, quest and private NPC response were applied",
		owner.player_data[1].experience == 25
		and owner.player_data[1].inventory.size() == 1
		and owner.game_data.quest_state["mist_ferry_intro"]["status"] == "completed"
		and owner.game_data.npc_personal_state["lin_tinglan"]["last_response"] == "ask"
		and NPSOutcomeLedger.new(owner).committed_event_count("mist_ferry_entrance") == 1)
	var quest_label: Label = chapter.find_child("Objective", true, false) as Label
	var result_label: Label = chapter.find_child("Status", true, false) as Label
	for _frame in range(2):
		await get_tree().process_frame
	check("in-game HUD shows completion, 25 XP and the acquired seal",
		quest_label != null and quest_label.text.contains("已完成")
		and result_label != null and result_label.text.contains("经验 25")
		and result_label.text.contains("旧钟朱印 ×1"))
	var scene_manager: Node = get_tree().root.get_node("SceneManager")
	var globals: Node = get_tree().root.get_node("Globals")
	var live_player = globals.call("get_player", 1)
	live_player.health_controller.hp = 7
	var valid_save_path := SaveFileManager.test_save_file_path
	SaveFileManager.test_save_file_path = "user://g07-w1_missing_save_directory/never_written.tres"
	chapter.call("_save_progress")
	check("failed Save button reports failure without claiming a write",
		not SaveFileManager.save_file_exists()
		and chapter.message_label.text.contains("保存失败")
		and not chapter.message_label.text.contains("进度已写入"))
	chapter.call("_save_and_leave")
	check("failed Save and Return keeps the chapter open with retry available",
		not SaveFileManager.save_file_exists()
		and not scene_manager.get("_loading_in_progress")
		and chapter.is_inside_tree()
		and chapter.message_label.text.contains("仍留在本地图"))

	SaveFileManager.test_save_file_path = valid_save_path
	chapter.call("_save_progress")
	check("successful Save button reports success and writes current chapter/player state",
		SaveFileManager.save_file_exists()
		and chapter.message_label.text.contains("进度已写入")
		and owner.game_data.level == "res://scenes/levels/mist_ferry_chapter.tscn"
		and owner.player_data[1].hp == 7)
	var returned_to_title: Array[Node] = []
	scene_manager.connect("load_complete", func(loaded: Node) -> void: returned_to_title.append(loaded), CONNECT_ONE_SHOT)
	chapter.call("_save_and_leave")
	for _frame in range(600):
		if not returned_to_title.is_empty():
			break
		await get_tree().process_frame
	var start_screen = returned_to_title.back() if not returned_to_title.is_empty() else null
	check("successful Save and Return reaches normal title with Continue enabled",
		start_screen != null and start_screen.is_inside_tree()
		and start_screen.continue_button.visible
		and not scene_manager.get("_loading_in_progress"))
	var continued_scenes: Array[Node] = []
	if start_screen != null:
		scene_manager.connect("load_complete", func(loaded: Node) -> void: continued_scenes.append(loaded), CONNECT_ONE_SHOT)
		start_screen.call("_on_continue_button_up")
	for _frame in range(600):
		if not continued_scenes.is_empty():
			break
		await get_tree().process_frame
	var resumed: Node = continued_scenes.back() if not continued_scenes.is_empty() else null
	var restored: SaveFileManager = manager.call("get_file_data")
	var continued_player = globals.call("get_player", 1)
	check("normal Continue reopens the chapter with saved player and story progress",
		resumed != null and resumed.get_script().resource_path == "res://scripts/mist_ferry_chapter.gd"
		and continued_player != null and continued_player.health_controller.hp == 7
		and restored.game_data.quest_state["mist_ferry_intro"]["status"] == "completed"
		and restored.player_data[1].experience == 25
		and restored.player_data[1].inventory.size() == 1
		and restored.nps_activations["mist_ferry_entrance"]["status"] == "committed"
		and (resumed.find_child("Objective", true, false) as Label).text.contains("已完成"))
	var replay_trigger = resumed.get_node("StoryTrigger")
	var replay_conductor = resumed.get_node("NPSConductor")
	replay_conductor.ended.connect(func(_id: String, outcome: String) -> void: endings.append(outcome))
	replay_trigger.player_in_range = true
	replay_trigger.interacted.emit()
	check("reopened chapter permits only read-only story replay",
		replay_conductor.active and replay_conductor._replay_only)
	replay_conductor.skip_all()
	for _frame in range(2):
		await get_tree().process_frame
	restored = manager.call("get_file_data")
	check("replay returns to map without a second grant",
		endings.back() == "replayed" and restored.player_data[1].experience == 25
		and restored.player_data[1].inventory.size() == 1)
	resumed.queue_free()
	await get_tree().process_frame
	var interrupted_music := load("res://scenes/nps/music_stage.tscn").instantiate() as NPSStage
	get_tree().root.add_child(interrupted_music)
	interrupted_music.prepare({"event_id": "music_interrupt_probe", "token": "lr17.4:abort"}, null, {})
	interrupted_music.play_stage()
	var interrupted_sound: AudioStreamPlayer = interrupted_music.get_node("Sound") as AudioStreamPlayer
	check("an interrupted standalone music Stage starts its bounded fade-in", interrupted_sound.playing
		and interrupted_sound.bus == "Music")
	interrupted_music.abort_stage()
	check("aborting the music Stage immediately stops playback and cancels its fade", interrupted_music.state == "aborted"
		and not interrupted_sound.playing and not interrupted_sound.stream_paused
		and interrupted_music.get("_fade_tween") == null)
	await get_tree().create_timer(0.3, true, false, true).timeout
	check("a canceled fade cannot restart music after Stage abort", not interrupted_sound.playing)
	interrupted_music.cleanup_stage()
	interrupted_music.queue_free()
	await get_tree().process_frame
	print("W1_RESULT passed=", passed, " failed=", failed.size())
	get_tree().quit(0 if failed.is_empty() else 2)
