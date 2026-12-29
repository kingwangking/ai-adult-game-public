extends SceneTree
## Regression for independent Review F-G06-27-01 on the actual original Level.
var passed: int = 0
var failed: Array[String] = []
var outcomes: Array[String] = []
var results: Array[Dictionary] = []
var recovery: Array[String] = []

func check(label: String, ok: bool) -> void:
    if ok:
        passed += 1
        print("G06_REJECT_PASS ", label)
    else:
        failed.append(label)
        push_error("G06_REJECT_FAIL " + label)

func wait_for_stage(conductor, expected_index: int, max_frames: int = 240) -> bool:
    for _i in range(max_frames):
        if conductor.active and conductor.stage_index == expected_index and is_instance_valid(conductor.current):
            return true
        await process_frame
    return false

func wait_for_host_result(expected_count: int, max_frames: int = 240) -> bool:
    for _i in range(max_frames):
        if results.size() >= expected_count:
            return true
        await process_frame
    return false

func finish_run() -> void:
    print("G06_REJECT_RESULT pass=", passed, " fail=", failed.size())
    quit(0 if failed.is_empty() else 2)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    SaveFileManager.test_save_file_path = "user://nps-rejection-validation.tres"
    var valid_path: String = SaveFileManager.get_save_file_path()
    if FileAccess.file_exists(valid_path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(valid_path))
    var dm = root.get_node("DataManager")
    dm.call("reset_file_data")
    var level = load("res://scenes/levels/Level.tscn").instantiate()
    root.add_child(level)
    for _i in range(4):
        await process_frame
    var conductor = level.get_node("NPSConductor")
    conductor.ended.connect(func(_name: String, status: String) -> void: outcomes.append(status))
    conductor.host_resolution.connect(func(result: Dictionary) -> void: results.append(result.duplicate(true)))
    conductor.recovery_required.connect(func(reason: String, _event: String) -> void: recovery.append(reason))
    var stages: Array[PackedScene] = conductor.sample_stages

    # Reviewer's actual negative path: every media stage completes, but mandatory
    # inspection was NOT done. Host must deny and the Stage must stay playable.
    check("completed-denial event starts", conductor.begin_host_presentation("reject-complete", "story",
            NPSOutcomeLedger.SKIP_AND_RESOLVE, {"inspect_seal": "inspect"}, ["inspect_seal"], stages))
    var stages_advanced := true
    for stage_number in range(stages.size()):
        if not conductor.active or not is_instance_valid(conductor.current):
            stages_advanced = false
            break
        var next = conductor.current.get_node_or_null("Next")
        if next == null:
            stages_advanced = false
            break
        next.emit_signal("pressed")
        if stage_number + 1 < stages.size():
            if not await wait_for_stage(conductor, stage_number + 1):
                stages_advanced = false
                break
        elif not await wait_for_host_result(1):
            stages_advanced = false
            break
    check("all media stages complete and reach Host denial", stages_advanced)
    check("completed-denial from Host is observed", not results.is_empty() and results.back().get("code") == "mandatory_checkpoint_missing")
    check("no false completed event emitted", outcomes.is_empty())
    check("game remains paused inside recovery", conductor.active and paused)
    check("mandatory letter is reentered for inspection", conductor.stage_index == 0 and conductor.current != null and conductor.current.get_node_or_null("Inspect") != null)
    check("persistent Host event is still pending", dm.call("get_file_data").nps_activations["reject-complete"]["status"] == "pending")
    check("recovery UI visible and explicit", conductor.recovery_code == "mandatory_checkpoint_missing" and conductor.get_node_or_null("NPSRecoveryBanner") != null)
    if not stages_advanced or not conductor.active or not is_instance_valid(conductor.current) or conductor.current.get_node_or_null("Inspect") == null:
        finish_run()
        return
    conductor.current.get_node("Inspect").emit_signal("pressed")
    conductor.retry_host_resolution()
    check("same activation committed only after required interaction", results.back().get("code") == "committed")
    check("exactly one real completed result", outcomes.size() == 1 and outcomes.back() == "completed" and not conductor.active and not paused)

    # Second negative trace: skip denial must NOT drop pending interaction.
    check("skipped-denial event starts", conductor.begin_host_presentation("reject-skip", "story",
            NPSOutcomeLedger.SKIP_AND_RESOLVE, {"inspect_seal": "inspect"}, ["inspect_seal"], stages))
    var before_skip: int = outcomes.size()
    conductor.skip_all()
    await process_frame
    check("skip Host denial reported", results.back().get("code") == "mandatory_checkpoint_missing")
    check("skip denial emits no successful terminal outcome", outcomes.size() == before_skip)
    check("skip denial reenters checkpoint", conductor.active and paused and conductor.stage_index == 0)
    if not conductor.active or not is_instance_valid(conductor.current) or conductor.current.get_node_or_null("Inspect") == null:
        finish_run()
        return
    conductor.current.get_node("Inspect").emit_signal("pressed")
    conductor.skip_all()
    await process_frame
    check("approved skip after inspection succeeds", results.back().get("code") == "committed"
            and outcomes.size() == before_skip + 1 and outcomes.back() == "skipped" and not conductor.active)

    # Inject a real ResourceSaver failure during resolution; same activation and
    # original user-save are not modified by test-only overrides.
    check("persist-failure event starts", conductor.begin_host_presentation("reject-persist", "story",
            NPSOutcomeLedger.SKIP_AND_RESOLVE, {}, [], stages))
    var before_fail: int = outcomes.size()
    SaveFileManager.test_save_file_path = "user://folder-that-is-not-present-g06-27/blocked.tres"
    conductor.skip_all()
    await process_frame
    check("save failure produces persist_failed", results.back().get("code") == "persist_failed")
    check("save failure cannot emit skipped/completed", outcomes.size() == before_fail and conductor.active and paused)
    SaveFileManager.test_save_file_path = valid_path
    conductor.retry_host_resolution()
    check("same pending activation retry actually commits", results.back().get("code") == "committed"
            and outcomes.size() == before_fail + 1 and outcomes.back() == "skipped")
    check("persisted commit is exactly one", dm.call("get_file_data").nps_activations["reject-persist"]["status"] == "committed")

    # The UI misses receipt notification: Host durable truth still prevents
    # re-consumption, and Replay is read-only with no second checkpoint.
    results.clear()
    check("lost ACK committed event cannot restart as new activation",
            not conductor.begin_host_presentation("reject-persist", "story",
                    NPSOutcomeLedger.SKIP_AND_RESOLVE, {}, [], stages))
    check("lost ACK handled as read-only replay", conductor.replay_host_presentation("reject-persist", stages))
    conductor.skip_all()
    await process_frame
    check("readonly replay remains distinct from successful settlement", not results.is_empty()
            and results.back().get("code") == "readonly_replay"
            and not outcomes.is_empty() and outcomes.back() == "replayed"
            and dm.call("get_file_data").nps_activations["reject-persist"]["status"] == "committed")
    check("no unexpected recovery left after final replay", not conductor.active and recovery.size() >= 3)

    # Deliberately remove the notification subscriber before a successful Host
    # commit. This models a missing UI event notification, NOT loss of durable
    # Host acknowledgment, which is synchronous in the current local runtime.
    var observer_count: int = results.size()
    for connection in conductor.get_signal_connection_list("host_resolution"):
        conductor.disconnect("host_resolution", connection["callable"])
    check("receipt observer deliberately disconnected", conductor.get_signal_connection_list("host_resolution").is_empty())
    check("lost-notification event activated", conductor.begin_host_presentation("lost-notification", "story",
            NPSOutcomeLedger.SKIP_AND_RESOLVE, {}, [], stages))
    conductor.skip_all()
    await process_frame
    check("success cannot depend on optional notification observer", results.size() == observer_count
            and not outcomes.is_empty() and outcomes.back() == "skipped" and not conductor.active)
    check("receipt persisted despite no UI receipt listener", dm.call("get_file_data").nps_activations["lost-notification"]["status"] == "committed")
    check("duplicate activation denied after missed notification",
            not conductor.begin_host_presentation("lost-notification", "story",
                    NPSOutcomeLedger.SKIP_AND_RESOLVE, {}, [], stages))
    check("replay is only legal retry after missed notification",
            conductor.replay_host_presentation("lost-notification", stages))
    conductor.skip_all()
    await process_frame
    check("missed notification replay never reissues business outcome", not outcomes.is_empty() and outcomes.back() == "replayed")

    level.queue_free()
    await process_frame
    finish_run()
