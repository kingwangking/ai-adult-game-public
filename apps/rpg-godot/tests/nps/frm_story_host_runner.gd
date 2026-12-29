extends SceneTree
## Host persistence/anti-duplication checks for FRM chapter-only presentations.

var passed: int = 0
var failed: Array[String] = []

func check(label: String, ok: bool) -> void:
	if ok:
		passed += 1
		print("FRM_HOST_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_HOST_FAIL " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	SaveFileManager.test_save_file_path = "user://frm-story-host-save.tres"
	var path: String = SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

	var owner := SaveFileManager.new()
	owner.game_data = DataGame.new()
	var player := DataPlayer.new()
	player.mana = 37.5
	player.stamina = 28.0
	owner.player_data[1] = player
	var ledger := NPSOutcomeLedger.new(owner)
	var departure := NPSApprovedEventCatalog.get_definition("frm_event_departure_from_home")
	var admission := NPSApprovedEventCatalog.get_definition("frm_event_qixuan_admission_trial")
	var bottle_sealed := NPSApprovedEventCatalog.get_definition("frm_event_mysterious_bottle_sealed")
	var bottle_drop := NPSApprovedEventCatalog.get_definition("frm_event_mysterious_bottle_green_liquid")
	var li_stream_aid := NPSApprovedEventCatalog.get_definition("frm_event_li_stream_aid")
	var mo_aftermath := NPSApprovedEventCatalog.get_definition("frm_event_mo_transfer_aftermath")
	var u4_treatment := NPSApprovedEventCatalog.get_definition("frm_event_li_chang_treatment")
	var u4_training := NPSApprovedEventCatalog.get_definition("frm_event_wind_art_training")
	var u4_raid := NPSApprovedEventCatalog.get_definition("frm_event_caixia_raid")
	var u4_return := NPSApprovedEventCatalog.get_definition("frm_event_frm_return_home")
	var bridge_script: GDScript = load("res://scripts/nps/frm_campaign_host_bridge.gd") as GDScript
	var bridge: Node = bridge_script.new()
	check("opening FRM events have isolated story flag contracts",
		departure.get("business_plan", {}).get("story_flag") == "frm.story.departure.completed"
		and admission.get("business_plan", {}).get("story_flag") == "frm.story.qixuan_named_disciple.placed")
	check("chapter contracts grant no player effects",
		departure.get("allowed_effects", {}).is_empty() and departure.get("mandatory", []).is_empty()
		and admission.get("allowed_effects", {}).is_empty() and admission.get("mandatory", []).is_empty())
	check("new canon events carry only their fixed source-timepoint receipts",
		bottle_sealed.get("business_plan", {}).get("story_flag") == "frm.story.mysterious_bottle.sealed_observed"
		and bottle_drop.get("business_plan", {}).get("story_flag") == "frm.story.mysterious_bottle.green_drop_observed"
		and li_stream_aid.get("business_plan", {}).get("story_flag") == "frm.story.li_stream_aid.completed"
		and mo_aftermath.get("business_plan", {}).get("story_flag") == "frm.story.mo_transfer.aftermath_observed"
		and bottle_sealed.get("allowed_effects", {}).is_empty() and bottle_sealed.get("mandatory", []).is_empty()
		and bottle_drop.get("allowed_effects", {}).is_empty() and bottle_drop.get("mandatory", []).is_empty()
		and li_stream_aid.get("allowed_effects", {}).is_empty() and li_stream_aid.get("mandatory", []).is_empty()
		and mo_aftermath.get("allowed_effects", {}).is_empty() and mo_aftermath.get("mandatory", []).is_empty())
	check("new event-to-scene hooks resolve native NPS scenes",
		load("res://scenes/nps/frm_mysterious_bottle_sealed.tscn") is PackedScene
		and load("res://scenes/nps/frm_mysterious_bottle_green_liquid.tscn") is PackedScene
		and load("res://scenes/nps/frm_li_stream_aid.tscn") is PackedScene
		and load("res://scenes/nps/frm_mo_transfer_aftermath.tscn") is PackedScene)
	check("Li stream-side aid is bound to its exact observation map",
		bridge._event_map_matches("frm_event_li_stream_aid", "u3_frm_map_caixia_gate_cliff")
		and not bridge._event_map_matches("frm_event_li_stream_aid", "frm_map_shenshou_valley")
		and not bridge._event_map_matches("unregistered_event", "u3_frm_map_caixia_gate_cliff"))
	check("U4 events use exact authored maps and no-reward Host flag contracts",
		bridge._event_map_matches("frm_event_li_chang_treatment", "u3_frm_map_li_chang_courtyard")
		and bridge._event_map_matches("frm_event_wind_art_training", "frm_map_shenshou_valley")
		and bridge._event_map_matches("frm_event_caixia_raid", "u3_frm_map_caixia_gate_cliff")
		and bridge._event_map_matches("frm_event_frm_return_home", "frm_map_rural_village")
		and u4_treatment.get("business_plan", {}).get("story_flag") == "frm.story.li_chang_treatment.completed"
		and u4_training.get("business_plan", {}).get("story_flag") == "frm.story.wind_art_training.completed"
		and u4_raid.get("business_plan", {}).get("story_flag") == "frm.story.caixia_raid.completed"
		and u4_return.get("business_plan", {}).get("story_flag") == "frm.story.frm_return_home.completed"
		and u4_treatment.get("allowed_effects", {}).is_empty() and u4_treatment.get("mandatory", []).is_empty()
		and u4_training.get("allowed_effects", {}).is_empty() and u4_training.get("mandatory", []).is_empty()
		and u4_raid.get("allowed_effects", {}).is_empty() and u4_raid.get("mandatory", []).is_empty()
		and u4_return.get("allowed_effects", {}).is_empty() and u4_return.get("mandatory", []).is_empty())
	check("U4 approved event paths resolve all integrated authored stages",
		load("res://scenes/nps/frm_li_chang_treatment.tscn") is PackedScene
		and load("res://scenes/nps/frm_wind_art_training.tscn") is PackedScene
		and load("res://scenes/nps/frm_caixia_raid.tscn") is PackedScene
		and load("res://scenes/nps/frm_return_home.tscn") is PackedScene)
	check("forged story flag is rejected by the event catalog",
		ledger.begin_activation("bad-frm", departure["event_id"], departure["skip_policy"],
			departure["allowed_effects"], departure["mandatory"], {"story_flag": "frm.story.forced"}).get("code") == "unapproved_reward")
	check("missing story plan cannot enter the Host ledger",
		ledger.begin_activation("missing-frm", departure["event_id"], departure["skip_policy"],
			departure["allowed_effects"], departure["mandatory"]).get("code") == "author_plan_required")

	var started := ledger.begin_activation("frm-departure", departure["event_id"],
		departure["skip_policy"], departure["allowed_effects"], departure["mandatory"], departure["business_plan"])
	check("departure enters the existing durable NPS ledger", started.get("code") == "created")
	var resolved := ledger.resolve_activation("frm-departure", "skip")
	check("skip settles the chapter flag without a reward", resolved.get("code") == "committed"
		and resolved.get("receipt", {}).get("business_effects") == {"story_flag": "frm.story.departure.completed", "status": "completed"})
	check("departure progression is saved in original DataGame quest state",
		owner.game_data.quest_state.get("frm.story.departure.completed", {}).get("activation_id") == "frm-departure")
	check("chapter settlement leaves XP and inventory untouched",
		owner.player_data[1].experience == 0 and owner.player_data[1].inventory.is_empty())
	check("chapter is counted only after Host flag and receipt agree",
		ledger.committed_event_count("frm-departure") == 1)
	check("retry and second activation cannot duplicate chapter progression",
		ledger.resolve_activation("frm-departure", "complete").get("code") == "already_committed"
		and ledger.begin_activation("frm-departure-retry", departure["event_id"],
			departure["skip_policy"], departure["allowed_effects"], departure["mandatory"],
			departure["business_plan"]).get("code") == "author_event_already_activated"
		and ledger.committed_event_count("frm-departure") == 1)

	var admission_start := ledger.begin_activation("frm-admission", admission["event_id"],
		admission["skip_policy"], admission["allowed_effects"], admission["mandatory"], admission["business_plan"])
	var admission_resolved := ledger.resolve_activation("frm-admission", "complete")
	check("admission event settles through the same Host path",
		admission_start.get("code") == "created" and admission_resolved.get("code") == "committed"
		and owner.game_data.quest_state.get("frm.story.qixuan_named_disciple.placed", {}).get("status") == "completed")
	check("both chapter flags coexist without changing combat inventory state",
		owner.game_data.quest_state.size() == 2 and owner.player_data[1].experience == 0
		and owner.player_data[1].inventory.is_empty())

	var new_story_events := [bottle_sealed, bottle_drop, li_stream_aid, mo_aftermath,
		u4_treatment, u4_training, u4_raid, u4_return]
	for index in new_story_events.size():
		var definition: Dictionary = new_story_events[index]
		var activation_id := "u3-story-%d" % index
		var created := ledger.begin_activation(activation_id, definition["event_id"],
			definition["skip_policy"], definition["allowed_effects"], definition["mandatory"], definition["business_plan"])
		var committed := ledger.resolve_activation(activation_id, "complete")
		check("authored story event settles one Host receipt without rewards: " + str(definition["event_id"]),
			created.get("code") == "created" and committed.get("code") == "committed"
			and not committed.get("receipt", {}).get("business_effects", {}).has("experience")
			and owner.player_data[1].experience == 0 and owner.player_data[1].inventory.is_empty())
		check("authored story event cannot be activated twice: " + str(definition["event_id"]),
			ledger.begin_activation(activation_id + "-again", definition["event_id"],
				definition["skip_policy"], definition["allowed_effects"], definition["mandatory"], definition["business_plan"])
				.get("code") == "author_event_already_activated")

	var loaded := SaveFileManager.load_save_file() as SaveFileManager
	var loaded_ledger := NPSOutcomeLedger.new(loaded)
	check("saved chapter flags and receipts survive a SaveFileManager reload",
		loaded.game_data.quest_state.get("frm.story.departure.completed", {}).get("status") == "completed"
		and loaded.game_data.quest_state.get("frm.story.qixuan_named_disciple.placed", {}).get("status") == "completed"
		and loaded.game_data.quest_state.get("frm.story.mysterious_bottle.sealed_observed", {}).get("status") == "completed"
		and loaded.game_data.quest_state.get("frm.story.mysterious_bottle.green_drop_observed", {}).get("status") == "completed"
		and loaded.game_data.quest_state.get("frm.story.li_stream_aid.completed", {}).get("status") == "completed"
		and loaded.game_data.quest_state.get("frm.story.mo_transfer.aftermath_observed", {}).get("status") == "completed"
		and loaded.game_data.quest_state.get("frm.story.li_chang_treatment.completed", {}).get("status") == "completed"
		and loaded.game_data.quest_state.get("frm.story.wind_art_training.completed", {}).get("status") == "completed"
		and loaded.game_data.quest_state.get("frm.story.caixia_raid.completed", {}).get("status") == "completed"
		and loaded.game_data.quest_state.get("frm.story.frm_return_home.completed", {}).get("status") == "completed"
		and is_equal_approx(loaded.player_data[1].mana, 37.5)
		and is_equal_approx(loaded.player_data[1].stamina, 28.0)
		and loaded_ledger.replay_receipt("frm-departure").get("code") == "readonly_replay"
		and loaded_ledger.committed_event_count("frm-admission") == 1)
	check("receipt replay is read-only and does not grant rewards",
		loaded_ledger.replay_receipt("frm-admission").get("code") == "readonly_replay"
		and loaded.player_data[1].experience == 0 and loaded.player_data[1].inventory.is_empty())
	var saved_flag: Dictionary = loaded.game_data.quest_state["frm.story.departure.completed"]
	loaded.game_data.quest_state["frm.story.departure.completed"] = {"status": "pending", "activation_id": "frm-departure"}
	check("tampered Host progression invalidates the committed count",
		loaded_ledger.committed_event_count("frm-departure") == 0)
	loaded.game_data.quest_state["frm.story.departure.completed"] = saved_flag

	bridge.free()
	print("FRM_HOST_RESULT passed=", passed, " failed=", failed.size())
	quit(0 if failed.is_empty() else 2)
