extends SceneTree
## Real persistent native DataPlayer inventory / Quest / NPC personal state.
var passed := 0
var failed: Array[String] = []
func check(label: String, ok: bool) -> void:
    if ok:
        passed += 1
        print("P2B_PASS ", label)
    else:
        failed.append(label)
        push_error("P2B_FAIL " + label)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    SaveFileManager.test_save_file_path = "user://nps-p2b-business-save.tres"
    var mode := "write"
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("mode="):
            mode = arg.trim_prefix("mode=")
    var path: String = SaveFileManager.get_save_file_path()
    if mode == "write" and FileAccess.file_exists(path):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    var owner: SaveFileManager = SaveFileManager.new() if mode == "write" else SaveFileManager.load_save_file()
    var ledger := NPSOutcomeLedger.new(owner)
    var definition := NPSApprovedEventCatalog.get_definition("mist_ferry_entrance")
    if mode == "write":
        var seeded := DataPlayer.new()
        seeded.hp = 10
        seeded.max_hp = 10
        owner.player_data[1] = seeded
        owner.game_data = DataGame.new()
        check("catalog returns approved event", not definition.is_empty())
        check("unknown event rejected", NPSApprovedEventCatalog.get_definition("fake_story").is_empty())
        check("malicious higher XP plan rejected", ledger.begin_activation("spoofed", "mist_ferry_entrance",
            definition["skip_policy"], definition["allowed_effects"], definition["mandatory"],
            {"experience": 999999}).get("code") == "unapproved_reward")
        var start := ledger.begin_activation("fixture-c1", definition["event_id"],
            definition["skip_policy"], definition["allowed_effects"], definition["mandatory"],
            definition["business_plan"])
        check("approved activation persisted", start.get("code") == "created")
        check("complete without checkpoints forbidden", ledger.resolve_activation("fixture-c1", "complete").get("code") == "mandatory_checkpoint_missing")
        check("inspect accepted", ledger.commit_checkpoint("fixture-c1", "inspect_seal", "fixture-c1:inspect_seal", "inspect", "朱印文字").get("code") == "applied")
        check("response accepted", ledger.commit_checkpoint("fixture-c1", "personal_reply", "fixture-c1:personal_reply", "personal_response", "ask").get("code") == "applied")
        SaveFileManager.test_save_file_path = "user://p2b-nonexistent-directory/blocked.tres"
        check("failed atomic write refuses settlement", ledger.resolve_activation("fixture-c1", "complete").get("code") == "persist_failed")
        check("failed write rolls back XP", owner.player_data[1].experience == 0)
        check("failed write rolls back quest state", owner.game_data.quest_state.is_empty())
        check("failed write leaves event pending", ledger.get_activation("fixture-c1")["status"] == "pending")
        SaveFileManager.test_save_file_path = path
        var result := ledger.resolve_activation("fixture-c1", "complete")
        check("real atomic Host settlement accepted", result.get("code") == "committed" and result.get("receipt", {}).has("business_effects"))
        check("XP exists on original DataPlayer", owner.player_data[1].experience == 25)
        check("original inventory has actual item", owner.player_data[1].inventory.size() == 1
            and owner.player_data[1].inventory[0].quantity == 1
            and owner.player_data[1].inventory[0].item.resource_name == "旧钟朱印")
        check("quest progression lives on DataGame", owner.game_data.quest_state.get("mist_ferry_intro", {}).get("status") == "completed")
        check("personal NPC memory lives on DataGame", owner.game_data.npc_personal_state.get("lin_tinglan", {}).get("last_response") == "ask")
        check("repeated reward cannot reapply", ledger.resolve_activation("fixture-c1", "complete").get("code") == "already_committed"
            and owner.player_data[1].experience == 25
            and owner.player_data[1].inventory[0].quantity == 1)
        check("same authored event cannot acquire another activation id", ledger.begin_activation("fixture-c2",
            definition["event_id"], definition["skip_policy"], definition["allowed_effects"],
            definition["mandatory"], definition["business_plan"]).get("code") == "author_event_already_activated")
        check("rejected second activation creates no Host receipt", ledger.get_activation("fixture-c2").is_empty())
    else:
        check("new process reads reward receipt", ledger.replay_receipt("fixture-c1").get("code") == "readonly_replay")
        check("new process reads XP 25", owner.player_data[1].experience == 25)
        check("new process reads exactly one item", owner.player_data[1].inventory.size() == 1
            and owner.player_data[1].inventory[0].quantity == 1)
        check("new process reads quest and NPC state", owner.game_data.quest_state.get("mist_ferry_intro", {}).get("status") == "completed"
            and owner.game_data.npc_personal_state.get("lin_tinglan", {}).get("last_response") == "ask")
        check("replay never regrants XP", ledger.resolve_activation("fixture-c1", "complete").get("code") == "already_committed"
            and owner.player_data[1].experience == 25)
    print("P2B_RESULT mode=", mode, " pass=", passed, " fail=", failed.size())
    quit(0 if failed.is_empty() else 2)
