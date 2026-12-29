extends SceneTree
## Genuine kill/restart of external Godot processes after durable write.
var passed: int = 0
var failed: int = 0

func _initialize() -> void:
    call_deferred("_run")

func check(label: String, ok: bool) -> void:
    if ok:
        passed += 1
        print("CRASH_PASS ", label)
    else:
        failed += 1
        push_error("CRASH_FAIL " + label)

func _run() -> void:
    SaveFileManager.test_save_file_path = "user://nps-crash-probe.tres"
    var phase: String = ""
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("phase="):
            phase = arg.trim_prefix("phase=")
    var path: String = SaveFileManager.get_save_file_path()
    if phase == "kill_after_effect" and FileAccess.file_exists(path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    var owner: SaveFileManager = SaveFileManager.new() if phase == "kill_after_effect" else SaveFileManager.load_save_file()
    var ledger := NPSOutcomeLedger.new(owner)
    if phase == "kill_after_effect":
        check("activate committed", ledger.begin_activation("crash-story", "c1-story", NPSOutcomeLedger.SKIP_AND_RESOLVE, {"inspect": "inspect"}, ["inspect"]).get("ok", false))
        check("effect receipt persisted", ledger.commit_checkpoint("crash-story", "inspect", "crash-story:inspect", "inspect", "accepted").get("code") == "applied")
        print("CRASH_INJECTION_EFFECT_SAVED")
        OS.kill(OS.get_process_id())
    elif phase == "kill_after_commit":
        check("effect survives kill", ledger.get_checkpoint_receipt("crash-story", "inspect").get("status") == "applied")
        check("story stays pending after first kill", ledger.get_activation("crash-story").get("status") == "pending")
        check("resolve persisted", ledger.resolve_activation("crash-story", "complete").get("code") == "committed")
        print("CRASH_INJECTION_OUTCOME_SAVED")
        OS.kill(OS.get_process_id())
    elif phase == "verify":
        check("Host receipt survives two hard-killed process instances", ledger.replay_receipt("crash-story").get("code") == "readonly_replay")
        check("outcome stable after two kills", ledger.committed_event_count("crash-story") == 1)
        check("duplicate resolve produces same receipt", ledger.resolve_activation("crash-story", "complete").get("code") == "already_committed")
        check("no write permitted after commit", ledger.commit_checkpoint("crash-story", "inspect", "crash-story:inspect", "inspect", "accepted").get("code") == "activation_not_pending")
    else:
        check("recognized phase", false)
    print("CRASH_RESULT phase=", phase, " pass=", passed, " fail=", failed)
    quit(0 if failed == 0 else 2)
