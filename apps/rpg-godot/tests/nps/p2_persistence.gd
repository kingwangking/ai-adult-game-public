extends SceneTree
## Three separate OS process runs; no real user saves or AI calls.
var pass_count: int = 0
var failure: Array[String] = []

func _initialize() -> void:
    call_deferred("_execute")

func verify(label: String, success: bool) -> void:
    if success:
        pass_count += 1
        print("P2_PASS ", label)
    else:
        failure.append(label)
        push_error("P2_FAIL " + label)

func _execute() -> void:
    SaveFileManager.test_save_file_path = "user://nps-p2-independent-validation.tres"
    var phase: String = "phase1"
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("phase="):
            phase = arg.trim_prefix("phase=")
    var path: String = SaveFileManager.get_save_file_path()
    if phase == "phase1" and FileAccess.file_exists(path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    var owner: SaveFileManager = SaveFileManager.new() if phase == "phase1" else SaveFileManager.load_save_file()
    var ledger := NPSOutcomeLedger.new(owner)
    if phase == "phase1":
        var a := ledger.begin_activation("act-s1", "event-c1", NPSOutcomeLedger.SKIP_AND_RESOLVE, {"inspect_seal": "inspect", "reply": "personal_response"}, ["inspect_seal"])
        verify("event activation persisted", a.get("code") == "created")
        verify("repeated begin returns original activation", ledger.begin_activation("act-s1", "event-c1", NPSOutcomeLedger.SKIP_AND_RESOLVE, {"inspect_seal": "inspect", "reply": "personal_response"}, ["inspect_seal"]).get("code") == "existing")
        var before := ledger.resolve_activation("act-s1", "skip")
        verify("mandatory checkpoint denies premature skip", before.get("code") == "mandatory_checkpoint_missing")
        var effect := ledger.commit_checkpoint("act-s1", "inspect_seal", "act-s1:inspect_seal", "inspect", "朱印文字")
        verify("inspect accepted and written to disk", effect.get("code") == "applied")
        verify("repeated effect is idempotent", ledger.commit_checkpoint("act-s1", "inspect_seal", "act-s1:inspect_seal", "inspect", "朱印文字").get("code") == "already_applied")
        verify("altered repeated effect denied", ledger.commit_checkpoint("act-s1", "inspect_seal", "act-s1:inspect_seal", "inspect", "伪造文字").get("code") == "checkpoint_conflict")
        verify("unstable effect key denied", ledger.commit_checkpoint("act-s1", "reply", "randomkey", "personal_response", "询问").get("code") == "unstable_effect_id")
        verify("future outcome remains pending after acknowledged inspect", ledger.get_activation("act-s1").get("status") == "pending")
    elif phase == "phase2":
        verify("new process restores activation", ledger.get_activation("act-s1").get("status") == "pending")
        verify("new process restores durable inspect receipt", ledger.get_checkpoint_receipt("act-s1", "inspect_seal").get("value") == "朱印文字")
        verify("replay before commit denied", ledger.replay_receipt("act-s1").get("code") == "replay_requires_committed")
        verify("expected-version rejects stale state", ledger.resolve_activation("act-s1", "complete", 0).get("code") == "version_conflict")
        var committed := ledger.resolve_activation("act-s1", "complete", int(ledger.get_activation("act-s1")["version"]))
        verify("host commits event only after inspect and persists receipt", committed.get("code") == "committed")
        verify("lost ACK retry returns identical committed receipt", ledger.resolve_activation("act-s1", "complete").get("code") == "already_committed")
        verify("committed activation count exactly once", ledger.committed_event_count("act-s1") == 1)
        var pending := ledger.begin_activation("act-s2", "event-c2", NPSOutcomeLedger.SKIP_DISPLAY_ONLY, {})
        verify("second event activation persisted", pending.get("code") == "created")
        verify("display-only skip cannot commit", ledger.resolve_activation("act-s2", "skip").get("code") == "display_skipped_pending")
        verify("display skip leaves pending activation", ledger.get_activation("act-s2").get("status") == "pending")
    elif phase == "phase3":
        verify("third process sees persisted committed C1", ledger.get_activation("act-s1").get("status") == "committed")
        verify("third process verifies Host receipt", ledger.replay_receipt("act-s1").get("code") == "readonly_replay")
        verify("cannot repeat checkpoint in replay", ledger.commit_checkpoint("act-s1", "inspect_seal", "act-s1:inspect_seal", "inspect", "朱印文字").get("code") == "activation_not_pending")
        verify("third process still sees pending C2", ledger.get_activation("act-s2").get("status") == "pending")
        verify("C2 can complete normally", ledger.resolve_activation("act-s2", "complete").get("code") == "committed")
        verify("new process reward identifier stable", ledger.replay_receipt("act-s1").get("receipt", {}).get("reward_key") == "act-s1:event_reward_once")
    else:
        verify("known test phase", false)
    print("P2_RESULT phase=", phase, " pass=", pass_count, " fail=", failure.size())
    quit(0 if failure.is_empty() else 2)
