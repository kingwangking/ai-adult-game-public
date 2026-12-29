extends SceneTree
## Independent-review F-G06-28-01 regression: no catalog event can finish
## through an old empty-plan Host/ledger route.
var passed: int = 0
var failed: Array[String] = []

func check(label: String, ok: bool) -> void:
    if ok:
        passed += 1
        print("CATALOG_PASS ", label)
    else:
        failed.append(label)
        push_error("CATALOG_FAIL " + label)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    SaveFileManager.test_save_file_path = "user://p28-p1-author-contract.tres"
    var path: String = SaveFileManager.get_save_file_path()
    if FileAccess.file_exists(path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    var owner: SaveFileManager = SaveFileManager.new()
    owner.player_data[1] = DataPlayer.new()
    owner.game_data = DataGame.new()
    var ledger := NPSOutcomeLedger.new(owner)
    var id: String = "mist_ferry_entrance"
    var definition: Dictionary = NPSApprovedEventCatalog.get_definition(id)
    var policy: String = definition["skip_policy"]
    check("catalog version and scope explicit", definition["contract_version"] == 1 and definition["contract_scope"] == "authored_story")
    check("missing plan with exact valid checkpoints denied",
        ledger.begin_activation("bad-1", id, policy, definition["allowed_effects"],
            definition["mandatory"]).get("code") == "author_plan_required")
    check("missing plan with weaker checkpoint contract denied",
        ledger.begin_activation("bad-2", id, policy, {"inspect_seal": "inspect"},
            ["inspect_seal"]).get("code") == "author_plan_required")
    check("missing plan may not reach durable ledger",
        owner.nps_activations.is_empty())
    check("unknown non-reward event denied",
        ledger.begin_activation("bad-3", "random_unknown", policy, {}, []).get("code") == "unknown_event")
    check("unauthorized non-reward event has no receipt", owner.nps_activations.is_empty())
    check("allowed debug fixture has separate explicit identity",
        ledger.begin_activation("debug-1", "nps_debug_preview", policy,
            {"inspect_seal": "inspect"}, ["inspect_seal"]).get("code") == "created")
    check("debug fixture cannot be edited into approved story",
        ledger.begin_activation("debug-1", id, policy, definition["allowed_effects"],
            definition["mandatory"], definition["business_plan"]).get("code") == "activation_conflict")

    # Actual original Level Conductor must reject the legacy shortcut too.
    var level: Node = load("res://scenes/levels/Level.tscn").instantiate()
    root.add_child(level)
    for _i in range(4):
        await process_frame
    var dm: Node = root.get_node("DataManager")
    dm.call("reset_file_data")
    var conductor = level.get_node("NPSConductor")
    check("legacy Conductor path cannot start catalog event with no reward",
        not conductor.begin_host_presentation("legacy-ui", id, policy,
            {"inspect_seal": "inspect"}, ["inspect_seal"], conductor.sample_stages))
    check("legacy Conductor denial does not pause original RPG",
        not conductor.active and not paused)
    check("separate debug event F8 route remains authorized",
        conductor.begin_host_presentation("debug-ui", "nps_debug_preview", policy,
            {"inspect_seal": "inspect"}, ["inspect_seal"], conductor.sample_stages))
    conductor.abort_all()
    await process_frame
    check("debug abort never commits Canon", not conductor.active and not paused
        and dm.call("get_file_data").nps_activations["debug-ui"]["status"] == "pending")
    level.queue_free()
    await process_frame

    # Reload malformed *historical* saved activations in a brand-new Resource:
    # they cannot be completed, checkpointed or replayed into trusted status.
    var stale := SaveFileManager.new()
    stale.player_data[1] = DataPlayer.new()
    stale.game_data = DataGame.new()
    stale.nps_activations["old-pending"] = {
        "event_id": id, "skip_policy": policy,
        "allowed_effects": {"inspect_seal": "inspect"}, "mandatory": ["inspect_seal"],
        "business_plan": {}, "status": "pending", "version": 1,
        "checkpoints": {"inspect_seal": {"status": "applied"}}, "outcome": {}
    }
    check("legacy invalid activation persisted for migration probe",
        stale.write_save_file() == OK)
    var persisted: SaveFileManager = SaveFileManager.load_save_file()
    var old_ledger := NPSOutcomeLedger.new(persisted)
    check("old saved pending event cannot resolve",
        old_ledger.resolve_activation("old-pending", "complete").get("code") == "author_contract_migration_required")
    check("old saved pending event cannot add checkpoint",
        old_ledger.commit_checkpoint("old-pending", "personal_reply",
            "old-pending:personal_reply", "personal_response", "ask").get("code") == "author_contract_migration_required")
    check("correct plan cannot silently adopt incompatible old activation",
        old_ledger.begin_activation("old-pending", id, policy, definition["allowed_effects"],
            definition["mandatory"], definition["business_plan"]).get("code") == "author_contract_migration_required")
    check("different activation cannot duplicate same author event from old save",
        old_ledger.begin_activation("another-id", id, policy, definition["allowed_effects"],
            definition["mandatory"], definition["business_plan"]).get("code") == "author_event_already_activated")
    check("stale event has no successful outcome",
        old_ledger.get_activation("old-pending").get("status") == "pending")

    # Prior unsafe COMMITTED records also must not be accepted as replayable
    # canonical events just because they once received a receipt.
    persisted.nps_activations["old-pending"]["status"] = "committed"
    persisted.nps_activations["old-pending"]["outcome"] = {
        "activation_id": "old-pending", "event_id": id, "status": "committed"
    }
    check("old unsafe committed event cannot replay",
        old_ledger.replay_receipt("old-pending").get("code") == "author_contract_migration_required")
    check("old unsafe committed event cannot claim already committed on Resolve",
        old_ledger.resolve_activation("old-pending", "complete").get("code") == "author_contract_migration_required")
    check("invalid legacy committed event is excluded from completed count",
        old_ledger.committed_event_count("old-pending") == 0)

    # Even if forged migration metadata/plan is added to the old record,
    # a COMMITTED author event lacking actual reward effects is invalid.
    var rewritten: Dictionary = persisted.nps_activations["old-pending"]
    rewritten["contract_scope"] = definition["contract_scope"]
    rewritten["contract_version"] = definition["contract_version"]
    rewritten["allowed_effects"] = definition["allowed_effects"]
    rewritten["mandatory"] = definition["mandatory"]
    rewritten["business_plan"] = definition["business_plan"]
    persisted.nps_activations["old-pending"] = rewritten
    check("apparently valid old committed event without rewards cannot replay",
        old_ledger.replay_receipt("old-pending").get("code") == "author_committed_effects_missing")
    check("legacy event remains excluded after forged contract metadata",
        old_ledger.committed_event_count("old-pending") == 0)

    # Authoritative correct flow still commits all actual effects exactly once.
    var proper := SaveFileManager.new()
    proper.game_data = DataGame.new()
    proper.player_data[1] = DataPlayer.new()
    var valid_ledger := NPSOutcomeLedger.new(proper)
    var good := valid_ledger.begin_activation("approved-1", id, policy,
        definition["allowed_effects"], definition["mandatory"], definition["business_plan"])
    check("correct authored contract is created", good.get("code") == "created")
    check("approved contract has pinned version/scope", valid_ledger.get_activation("approved-1")["contract_version"] == 1)
    valid_ledger.commit_checkpoint("approved-1", "inspect_seal", "approved-1:inspect_seal", "inspect", "seal")
    valid_ledger.commit_checkpoint("approved-1", "personal_reply", "approved-1:personal_reply", "personal_response", "ask")
    var committed := valid_ledger.resolve_activation("approved-1", "complete")
    check("author story commits only with actual business effects",
        committed.get("code") == "committed" and committed.get("receipt", {}).has("business_effects")
        and proper.player_data[1].experience == 25 and proper.player_data[1].inventory.size() == 1
        and proper.game_data.quest_state["mist_ferry_intro"]["status"] == "completed")
    check("valid authored committed event is counted exactly once",
        valid_ledger.committed_event_count("approved-1") == 1)
    proper.player_data[1].experience = 0
    proper.player_data[1].inventory.clear()
    proper.game_data.npc_personal_state["lin_tinglan"] = {"last_response": "later_response", "activation_id": "later-activation"}
    check("completed event count is stable after XP is spent, reward is consumed, and NPC state advances",
        valid_ledger.committed_event_count("approved-1") == 1)
    check("second activation ID cannot commit same authored story",
        valid_ledger.begin_activation("approved-2", id, policy, definition["allowed_effects"],
            definition["mandatory"], definition["business_plan"]).get("code") == "author_event_already_activated")
    check("replay is read-only for approved business receipt",
        valid_ledger.replay_receipt("approved-1").get("code") == "readonly_replay")
    print("CATALOG_RESULT passed=", passed, " failed=", failed.size())
    quit(0 if failed.is_empty() else 2)
