extends SceneTree
## End-to-end Level -> Conductor -> SaveFileManager with a native Host receipt.
var passed: int = 0
var failures: Array[String] = []
var receipt_events: Array[Dictionary] = []
var checkpoints: Array[Dictionary] = []

func check(label: String, ok: bool) -> void:
    if ok:
        passed += 1
        print("P2_E2E_PASS ", label)
    else:
        failures.append(label)
        push_error("P2_E2E_FAIL " + label)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    SaveFileManager.test_save_file_path = "user://nps-p2-endtoend.tres"
    var path: String = SaveFileManager.get_save_file_path()
    if FileAccess.file_exists(path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    var dm := root.get_node_or_null("DataManager")
    check("single upstream DataManager exists", dm != null)
    if dm == null:
        quit(3)
        return
    dm.call("reset_file_data")
    var level = load("res://scenes/levels/Level.tscn").instantiate()
    root.add_child(level)
    for _i in range(3):
        await process_frame
    var conductor = level.get_node("NPSConductor")
    conductor.host_resolution.connect(func(result: Dictionary) -> void: receipt_events.append(result.duplicate(true)))
    conductor.checkpoint_receipt.connect(func(_c: String, r: Dictionary) -> void: checkpoints.append(r.duplicate(true)))
    var stages: Array[PackedScene] = conductor.sample_stages
    var allowed: Dictionary = {"inspect_seal": "inspect", "inspect_panel_three": "inspect"}
    check("starts an approved Host event", conductor.begin_host_presentation("e2e-event", "test_nps_legacy_e2e", NPSOutcomeLedger.SKIP_AND_RESOLVE, allowed, ["inspect_seal"], stages))
    check("world paused while stage plays", paused and conductor.active)
    conductor.skip_all()
    await process_frame
    check("unmet mandatory checkpoint skip denied by durable Host", receipt_events.size() == 1 and receipt_events[-1].get("code") == "mandatory_checkpoint_missing")
    check("denied skip keeps required interactive stage visible", paused and conductor.active and conductor.stage_index == 0 and conductor.current.get_node_or_null("Inspect") != null)
    check("Host saved event remains pending", dm.call("get_file_data").nps_activations["e2e-event"]["status"] == "pending")
    check("no duplicate activation while recovery is active", not conductor.begin_host_presentation("e2e-event", "test_nps_legacy_e2e", NPSOutcomeLedger.SKIP_AND_RESOLVE, allowed, ["inspect_seal"], stages))
    conductor.current.get_node("Inspect").emit_signal("pressed")
    check("real Stage sends a persisted effect receipt", checkpoints.size() == 1 and checkpoints[0].get("code") == "applied")
    check("result is pending until completion even after inspected", dm.call("get_file_data").nps_activations["e2e-event"]["status"] == "pending")
    conductor.skip_all()
    await process_frame
    check("approved skip after mandatory checkpoint commits only once", receipt_events.size() == 2 and receipt_events[-1].get("code") == "committed")
    check("normal RPG level/camera still exist", level.get_node_or_null("GameCamera2D") != null and not paused)
    check("read-only replay of committed event begins", conductor.replay_host_presentation("e2e-event", stages))
    conductor.current.get_node("Inspect").emit_signal("pressed")
    check("replay does not create another Host effect", checkpoints.size() == 1)
    conductor.skip_all()
    await process_frame
    check("replay result is read-only", receipt_events.size() == 3 and receipt_events[-1].get("code") == "readonly_replay")
    check("world unpaused after replay", not paused and not conductor.active)
    dm.call("save_game")
    dm.call("load_file_data")
    check("upstream normal Save and Load preserve Host outcomes", dm.call("get_file_data").nps_activations["e2e-event"]["status"] == "committed")
    check("upstream normal Save and Load preserve level path", dm.call("get_file_data").game_data.level == level.scene_file_path)
    print("P2_E2E_RESULT pass=", passed, " fail=", failures.size())
    level.queue_free()
    await process_frame
    quit(0 if failures.is_empty() else 2)
