extends SceneTree
## Original Level → approved author event → 5 native Stages → atomic RPG outcome.
var passes := 0
var failures: Array[String] = []
var resolved: Array[Dictionary] = []
var endings: Array[String] = []
var checkpoint_results: Array[Dictionary] = []

func check(label: String, ok: bool) -> void:
    if ok:
        passes += 1
        print("P2B_LEVEL_PASS ", label)
    else:
        failures.append(label)
        push_error("P2B_LEVEL_FAIL " + label)

func wait_for_stage(conductor, expected_index: int, required_child: String, max_frames: int = 240) -> bool:
    for _i in range(max_frames):
        if conductor.active and conductor.stage_index == expected_index and is_instance_valid(conductor.current):
            if conductor.current.get_node_or_null(required_child) != null:
                return true
        await process_frame
    return false

func wait_for_inactive(conductor, max_frames: int = 240) -> bool:
    for _i in range(max_frames):
        if not conductor.active:
            return true
        await process_frame
    return false

func finish_run() -> void:
    print("P2B_LEVEL_RESULT pass=", passes, " fail=", failures.size())
    quit(0 if failures.is_empty() else 2)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    SaveFileManager.test_save_file_path = "user://nps-p2b-level-flow.tres"
    var save_path := SaveFileManager.get_save_file_path()
    if FileAccess.file_exists(save_path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
    var dm = root.get_node("DataManager")
    dm.call("reset_file_data")
    var owner: SaveFileManager = dm.call("get_file_data")
    owner.game_data = DataGame.new()
    var pdata := DataPlayer.new()
    pdata.hp = 10
    pdata.max_hp = 10
    owner.player_data[1] = pdata
    var level = load("res://scenes/levels/Level.tscn").instantiate()
    root.add_child(level)
    for _n in range(5):
        await process_frame
    var conductor = level.get_node("NPSConductor")
    conductor.host_resolution.connect(func(result: Dictionary) -> void: resolved.append(result.duplicate(true)))
    conductor.ended.connect(func(_id: String, outcome: String) -> void: endings.append(outcome))
    conductor.checkpoint_receipt.connect(func(_id: String, result: Dictionary) -> void: checkpoint_results.append(result.duplicate(true)))
    var stages: Array[PackedScene] = conductor.sample_stages.duplicate()
    stages.append(load("res://scenes/nps/choice_stage.tscn"))
    check("four media plus final personal choice", stages.size() == 5)
    check("trusted catalog event starts inside original RPG Level",
        conductor.begin_catalog_presentation("level-c1-stable", "mist_ferry_entrance", stages))
    check("Host-backed scene holds pause", paused and conductor.active)
    conductor.current.get_node("Inspect").emit_signal("pressed")
    check("actual letter checkpoint persisted", checkpoint_results.size() == 1 and checkpoint_results[-1].get("code") == "applied")
    var advanced_to_choice := true
    for stage_number in range(4):
        if not conductor.active or not is_instance_valid(conductor.current):
            advanced_to_choice = false
            break
        var next = conductor.current.get_node_or_null("Next")
        if next == null:
            advanced_to_choice = false
            break
        next.emit_signal("pressed")
        if not await wait_for_stage(conductor, stage_number + 1, "Ask" if stage_number == 3 else "Next"):
            advanced_to_choice = false
            break
    check("personal response Stage reached", advanced_to_choice and conductor.stage_index == 4 and conductor.current.get_node_or_null("Ask") != null)
    if not advanced_to_choice:
        finish_run()
        return
    conductor.current.get_node("Ask").emit_signal("pressed")
    var settled: bool = await wait_for_inactive(conductor)
    check("Host recorded personal response", checkpoint_results.size() == 2 and checkpoint_results[-1].get("code") == "applied")
    check("authored actual gameplay settlement committed", resolved.size() == 1 and resolved[-1].get("code") == "committed")
    check("completed only after business commit", settled and endings.size() == 1 and endings[0] == "completed" and not conductor.active and not paused)
    if not settled:
        finish_run()
        return
    check("game XP present in original DataPlayer", owner.player_data[1].experience == 25)
    check("real player inventory item acquired", owner.player_data[1].inventory.size() == 1 and owner.player_data[1].inventory[0].item.resource_name == "旧钟朱印")
    check("quest is completed in original DataGame", owner.game_data.quest_state["mist_ferry_intro"]["status"] == "completed")
    check("NPC private response kept", owner.game_data.npc_personal_state["lin_tinglan"]["last_response"] == "ask")
    dm.call("save_game")
    dm.call("load_file_data")
    var loaded: SaveFileManager = dm.call("get_file_data")
    check("legacy RPG Save/Load preserves quest and NPC business state",
        loaded.game_data.quest_state["mist_ferry_intro"]["status"] == "completed"
        and loaded.game_data.npc_personal_state["lin_tinglan"]["last_response"] == "ask")
    check("legacy RPG Save/Load keeps XP and inventory", loaded.player_data[1].experience == 25
        and loaded.player_data[1].inventory.size() == 1)
    check("replay in same Level allowed but read-only",
        conductor.replay_host_presentation("level-c1-stable", stages))
    conductor.skip_all()
    await process_frame
    check("replay is not completed again", endings[-1] == "replayed" and loaded.player_data[1].experience == 25)
    check("unapproved new business event denied",
        not conductor.begin_catalog_presentation("fake-activation", "fake-story", stages))
    level.queue_free()
    await process_frame
    # AudioStreamPlaybackWAV is released asynchronously by the mixer after the Level exits.
    await create_timer(0.25).timeout
    finish_run()
