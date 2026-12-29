extends Node

const VALLEY_SCENE := "res://scenes/levels/frm_shenshou_valley.tscn"

var passed := 0
var failed: Array[String] = []

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://frm-training-dummy-guidance-test.tres"
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DataManager.reset_file_data()
	DataManager.get_file_data().game_data = DataGame.new()

	var packed := load(VALLEY_SCENE) as PackedScene
	var level := packed.instantiate() as FRMWorldLevel if packed != null else null
	if level == null:
		_check("valley scene loads for the focused dummy guidance check", false)
		_finish()
		return
	get_tree().root.add_child(level)
	await _wait_frames(8)
	await level.init_scene()
	await _wait_frames(2)

	var dummy := level.dummy as FRMTrainingDummy
	var player := Globals.get_player(1) as PlayerEntity
	var status := dummy.find_child("TargetStatus", true, false) as Label if dummy != null else null
	var attack_hint := dummy.find_child("TargetAttackHint", true, false) as Label if dummy != null else null
	_check("fresh valley has a locked practice dummy and an unarmed player",
		dummy != null and player != null
		and not level.campaign.has_flag("frm_training_dummy_unlocked")
		and not level.campaign.has_flag("frm_straw_practice_gear_owned"))
	_check("locked dummy HUD tells the player to approach and press E to claim the practice rod",
		status != null and status.text.contains("靠近后按 E")
		and attack_hint != null and attack_hint.text.contains("先靠近按 E 领取练习木条")
		and not status.text.contains("按 A") and not attack_hint.text.contains("按 A"))

	level.campaign.set_flag("frm_mo_medicine_instruction")
	var practice_started := level._begin_dummy_practice()
	_check("the Host dummy interaction grants the existing unlock and temporary practice gear",
		practice_started
		and level.campaign.has_flag("frm_training_dummy_unlocked")
		and level.campaign.has_flag("frm_straw_practice_gear_owned")
		and player.weapon != null)
	_check("unlocked dummy HUD now directs the player to attack with A",
		status != null and status.text.contains("按 A")
		and not status.text.contains("领取练习木条")
		and attack_hint != null and attack_hint.text.contains("按 A")
		and not attack_hint.text.contains("领取练习木条"))
	player.global_position = dummy.global_position - Vector2(12.0, 0.0)
	player.velocity = Vector2.ZERO
	player.facing = Vector2.RIGHT
	var dummy_hp_before := level.dummy_health.hp
	_press_key(KEY_A)
	await _wait_frames(4)
	_release_key(KEY_A)
	await _wait_frames(12)
	_check("first real A strike after unlock reaches the practice dummy", level.dummy_health.hp < dummy_hp_before)
	await _wait_frames(24)
	var playback := player.animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	_check("the first A strike leaves attack playback cleanly after its action ends",
		not player.is_attacking and playback != null and playback.get_current_node() != &"attack")

	dummy.set_basic_practice_completed(true)
	var target_panel := dummy.find_child("TrainingTargetPanel", true, false) as Control
	var target_title := dummy.find_child("TargetTitle", true, false) as Label
	_check("the compact completion card remains available while the bottle objective has not advanced",
		target_panel != null and target_panel.visible
		and target_title != null and target_title.text.contains("草人练习已完成"))
	var bottle_flag_set := level.campaign.set_flag("frm_green_bottle_found")
	dummy.call("_process", 0.13)
	_check("the completed dummy card leaves the scene HUD after the bottle route advances",
		bottle_flag_set and not target_panel.visible
		and bool(level.campaign.call("has_flag", "frm_green_bottle_found")))
	dummy.set_basic_practice_completed(false)
	_check("an unfinished dummy keeps its actionable card even if a later flag is present",
		target_panel.visible and not bool(dummy.call("_completed_guidance_is_superseded")))

	_finish()

func _wait_frames(count: int) -> void:
	for _frame in range(count):
		await get_tree().physics_frame

func _press_key(keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = true
	Input.parse_input_event(event)

func _release_key(keycode: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = false
	Input.parse_input_event(event)

func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_DUMMY_GUIDANCE_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_DUMMY_GUIDANCE_FAIL " + label)

func _finish() -> void:
	print("FRM_DUMMY_GUIDANCE_RESULT passed=%d failed=%d" % [passed, failed.size()])
	get_tree().quit(0 if failed.is_empty() else 1)
