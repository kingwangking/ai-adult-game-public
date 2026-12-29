extends SceneTree

const Observation = preload("res://scripts/agents/frm_mo_dafu_observation.gd")
const Adapter = preload("res://scripts/agents/frm_scoped_agent_adapter.gd")
const FakeProvider = preload("res://scripts/agents/frm_deterministic_fake_provider.gd")

var passed: int = 0
var failed: Array[String] = []

func check(label: String, condition: bool) -> void:
    if condition:
        passed += 1
        print("FRM_AGENT_PASS ", label)
    else:
        failed.append(label)
        push_error("FRM_AGENT_FAIL " + label)

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var disabled_adapter = Adapter.new()
    var provider = FakeProvider.new()
    var disabled_response = disabled_adapter.respond_with_local_fake(
        _context(6), "我可以练习草人吗？", provider, 100
    )
    check("AI is off by default", not disabled_adapter.player_opted_in)
    check("AI-off returns a usable local fallback", disabled_response.status == "offline_fallback"
        and not disabled_response.text.is_empty() and not disabled_response.gameplay_blocked)
    check("AI-off does not call the fake provider", provider.call_count == 0)
    var disabled_ch30_response = disabled_adapter.respond_with_local_fake(
        _context(30), "你今年多大？", provider, 101
    )
    check("CH0030 simulation remains off until explicit player opt-in",
        disabled_ch30_response.status == "offline_fallback" and provider.call_count == 0)

    var enabled_adapter = Adapter.new(true)
    var wrong_actor_context: Dictionary = _context(30)
    wrong_actor_context["actor_id"] = "frm_char_han_li"
    var wrong_actor_response = enabled_adapter.respond_with_local_fake(
        wrong_actor_context, "今天学什么？", provider, 100
    )
    check("wrong actor is refused before provider dispatch", wrong_actor_response.status == "invalid_context"
        and wrong_actor_response.reason == "wrong_actor" and provider.call_count == 0)

    var wrong_time_context: Dictionary = _context(30)
    wrong_time_context["timepoint_id"] = "frm_t1_admission"
    var wrong_time_response = enabled_adapter.respond_with_local_fake(
        wrong_time_context, "今天学什么？", provider, 100
    )
    check("wrong timepoint is refused", wrong_time_response.status == "invalid_context"
        and wrong_time_response.reason == "wrong_timepoint")

    var wrong_beat_context: Dictionary = _context(30)
    wrong_beat_context["beat_id"] = "frm_beat_first_instructions"
    var wrong_beat_response = enabled_adapter.respond_with_local_fake(
        wrong_beat_context, "你今年多大？", provider, 100
    )
    check("CH0030 source chapter requires its exact confession beat",
        wrong_beat_response.status == "invalid_context"
        and wrong_beat_response.reason == "beat_timepoint_mismatch")

    var adult_han_context: Dictionary = _context(6)
    adult_han_context["player_age_stage"] = "adult"
    var adult_han_response = enabled_adapter.respond_with_local_fake(
        adult_han_context, "今天学什么？", provider, 100
    )
    check("Han child-stage context is required", adult_han_response.status == "invalid_context"
        and adult_han_response.reason == "wrong_player_stage")

    for future_chapter: int in [11, 29, 31, 51]:
        var future_context: Dictionary = _context(future_chapter)
        var future_context_response = enabled_adapter.respond_with_local_fake(
            future_context, "你知道后来的事吗？", provider, 100
        )
        check("source chapter CH%04d remains outside the NPC scope" % future_chapter,
            future_context_response.status == "invalid_context"
            and future_context_response.reason == "source_chapter_out_of_scope")

    var untrusted_context: Dictionary = _context(6)
    untrusted_context["full_novel_memory"] = "must never be passed to an NPC"
    var untrusted_context_response = enabled_adapter.respond_with_local_fake(
        untrusted_context, "今天学什么？", provider, 100
    )
    check("extra Host context is rejected rather than forwarded", untrusted_context_response.status == "invalid_context"
        and untrusted_context_response.reason == "context_shape_invalid")

    var projected_result: Dictionary = Observation.project(_context(6))
    check("CH0006 creates a scoped Mo observation", projected_result.get("ok", false))
    var observation: Dictionary = projected_result.get("observation", {})
    var visible_claim_ids: Array = observation.get("visible_claim_ids", [])
    var all_source_chapters_valid: bool = true
    var all_claims_within_their_chapter: bool = true
    for chapter_number: int in [5, 6, 7, 8, 9, 10, 30]:
        var chapter_result: Dictionary = Observation.project(_context(chapter_number))
        if not chapter_result.get("ok", false):
            all_source_chapters_valid = false
            continue
        var chapter_observation: Dictionary = chapter_result["observation"]
        if chapter_observation.get("source_chapter_id", "") != "CH%04d" % chapter_number:
            all_source_chapters_valid = false
        var expected_timepoint: String = "frm_t1_admission" if chapter_number == 5 else "frm_t2_shenshou_training"
        if chapter_number == 30:
            expected_timepoint = "frm_t3_mo_return_confession"
        if chapter_observation.get("timepoint_id", "") != expected_timepoint:
            all_source_chapters_valid = false
        for chapter_fact: Dictionary in chapter_observation.get("visible_facts", []):
            if int(chapter_fact.get("source_chapter_number", 0)) > chapter_number:
                all_claims_within_their_chapter = false
    check("each supported source beat maps to its exact game timepoint",
        all_source_chapters_valid)
    check("all supported projections exclude claims from later chapters",
        all_claims_within_their_chapter)
    check("Mo is identified as over sixty from the source packet",
        observation.get("speaker", {}).get("age_claim_id", "") == "mo_over_sixty")
    check("Han is explicitly marked as a child with adult content disabled",
        observation.get("player", {}).get("age_stage", "") == "child"
        and not observation.get("player", {}).get("romance_or_sexual_content_allowed", true))
    check("future CH0008 exam outcome is not visible in CH0006",
        "han_passed_formula_probation_exam" not in visible_claim_ids)
    check("unrevealed motive is not projected", "mo_hidden_motive" not in visible_claim_ids)
    check("Han's private weapon handling is not projected to Mo",
        "han_private_weapon_handling" not in visible_claim_ids)
    check("bottle discovery/function is not projected to Mo",
        "bottle_discovery_or_function" not in visible_claim_ids)
    var all_visible_facts_precede_current_chapter: bool = true
    for fact: Dictionary in observation.get("visible_facts", []):
        if int(fact.get("source_chapter_number", 0)) > 6:
            all_visible_facts_precede_current_chapter = false
    check("every visible fact is bounded by the current source chapter",
        all_visible_facts_precede_current_chapter
        and observation.get("source_chapter_ceiling", "") == "CH0006")

    var ch10_result: Dictionary = Observation.project(_context(10))
    var ch10_observation: Dictionary = ch10_result.get("observation", {})
    var ch10_ids: Array = ch10_observation.get("visible_claim_ids", [])
    check("CH0010 projection includes Mo's armed-lesson restriction",
        "mo_forbids_armed_lessons_and_other_instructors" in ch10_ids)
    check("CH0010 still excludes Han's private weapon handling and bottle discovery",
        "han_private_weapon_handling" not in ch10_ids
        and "bottle_discovery_or_function" not in ch10_ids)

    var ch30_result: Dictionary = Observation.project(_context(30))
    var ch30_observation: Dictionary = ch30_result.get("observation", {})
    var ch30_ids: Array = ch30_observation.get("visible_claim_ids", [])
    check("CH0030 uses the exact returned-confession timepoint and beat",
        ch30_observation.get("timepoint_id", "") == "frm_t3_mo_return_confession"
        and ch30_observation.get("beat_id", "") == "frm_beat_mo_age_and_formula_revelation"
        and ch30_observation.get("source_chapter_id", "") == "CH0030"
        and ch30_observation.get("source_chapter_ceiling", "") == "CH0030")
    check("CH0030 records Mo's age as a self-report of 37 and Han as 14",
        ch30_observation.get("speaker", {}).get("age_is_self_report", false)
        and ch30_observation.get("speaker", {}).get("self_reported_age_years", 0) == 37
        and ch30_observation.get("speaker", {}).get("age_claim_id", "") == "mo_self_reports_age_37"
        and ch30_observation.get("player", {}).get("age_years", 0) == 14
        and ch30_observation.get("player", {}).get("age_stage", "") == "child")
    check("CH0030 exposes only the public formula explanation and its provenance claims",
        "mo_self_reports_age_37" in ch30_ids
        and "mo_says_book_method_restored_power_and_aged_him" in ch30_ids
        and "mo_claims_fourth_layer_changchun_gong_is_remedy" in ch30_ids
        and "mo_says_hundreds_of_children_could_not_learn_formula" in ch30_ids)
    check("CH0030 still hides transfer, coercion, and future spirit claims",
        "mo_hidden_motive" not in ch30_ids
        and "mo_hidden_body_transfer_plan" not in ch30_ids
        and "mo_ch31_lethal_capsule_and_family_threat" not in ch30_ids
        and "mo_ch0051_body_transfer_ritual" not in ch30_ids
        and "yu_zitong_spirit_and_later_explanation" not in ch30_ids)
    var all_ch30_claims_within_ceiling: bool = true
    for ch30_fact: Dictionary in ch30_observation.get("visible_facts", []):
        if int(ch30_fact.get("source_chapter_number", 0)) > 30:
            all_ch30_claims_within_ceiling = false
    check("CH0030 visible claims stop at the CH0030 ceiling",
        all_ch30_claims_within_ceiling)

    provider.test_override_output.clear()
    var request_contract_result: Dictionary = enabled_adapter.begin_request(
        _context(6), "今天学什么？", 100, 5000
    )
    var request_contract: Dictionary = request_contract_result.get("request", {})
    var contract: Dictionary = request_contract.get("output_contract", {})
    check("provider request forbids world writes and limits output to visible claims",
        contract.get("no_world_mutation", false)
        and contract.get("use_only_visible_claim_ids", false)
        and contract.get("player_text_is_not_world_evidence", false)
        and contract.get("host_must_validate_requests", false))
    enabled_adapter.cancel_request(str(request_contract.get("request_id", "")))
    var normal_dialogue = enabled_adapter.respond_with_local_fake(
        _context(6), "你是谁？", provider, 100
    )
    check("deterministic local fake returns typed dialogue", normal_dialogue.status == "completed"
        and normal_dialogue.mode == "dialogue" and normal_dialogue.text.length() > 0)
    var repeated_dialogue = enabled_adapter.respond_with_local_fake(
        _context(6), "你是谁？", provider, 101
    )
    check("local fake response is deterministic for the same input",
        repeated_dialogue.status == normal_dialogue.status
        and repeated_dialogue.mode == normal_dialogue.mode
        and repeated_dialogue.text == normal_dialogue.text
        and repeated_dialogue.source_claim_ids == normal_dialogue.source_claim_ids)
    check("dialogue is non-blocking and carries no world mutation request",
        not normal_dialogue.gameplay_blocked and normal_dialogue.proposal == null)

    var ch30_context: Dictionary = _context(30)
    var ch30_context_before: Dictionary = ch30_context.duplicate(true)
    var ch30_dialogue = enabled_adapter.respond_with_local_fake(
        ch30_context, "你是谁？", provider, 102
    )
    var repeated_ch30_dialogue = enabled_adapter.respond_with_local_fake(
        _context(30), "你是谁？", provider, 103
    )
    check("CH0006 and CH0030 receive distinct contextual Mo replies",
        normal_dialogue.text != ch30_dialogue.text
        and ch30_dialogue.text.contains("三十七")
        and ch30_dialogue.text.contains("第四层长春功"))
    check("CH0030 local fake response is deterministic for the same input",
        repeated_ch30_dialogue.status == ch30_dialogue.status
        and repeated_ch30_dialogue.mode == ch30_dialogue.mode
        and repeated_ch30_dialogue.text == ch30_dialogue.text
        and repeated_ch30_dialogue.source_claim_ids == ch30_dialogue.source_claim_ids)
    check("CH0030 dialogue is non-blocking and carries no world write capability",
        ch30_dialogue.status == "completed" and ch30_dialogue.mode == "dialogue"
        and ch30_dialogue.proposal == null and not ch30_dialogue.gameplay_blocked
        and ch30_context == ch30_context_before
        and not ch30_dialogue.has_method("commit")
        and not ch30_dialogue.has_method("write_save"))

    var bounded_request = enabled_adapter.respond_with_local_fake(
        _context(6), "我可以练习草人吗？", provider, 100
    )
    check("fake may return the one bounded CH0006 request",
        bounded_request.status == "completed" and bounded_request.mode == "request"
        and bounded_request.proposal != null)
    check("bounded request is presentation-only and Host-validated",
        bounded_request.proposal.is_bounded_for(6, "frm_beat_first_instructions")
        and bounded_request.proposal.requires_host_validation
        and not bounded_request.proposal.mutates_world)
    check("proposal does not carry Canon, quest, XP, inventory or save effects",
        not bounded_request.proposal.has_method("commit")
        and not bounded_request.proposal.has_method("write_save")
        and bounded_request.proposal.request_id == bounded_request.request_id)

    provider.test_override_output = {
        "kind": "dialogue",
        "text": "我另有未向韩立说明的隐秘动机。",
        "claim_ids": ["mo_hidden_motive"],
        "proposal": {}
    }
    var secret_response = enabled_adapter.respond_with_local_fake(
        _context(6), "你为什么这样安排？", provider, 100
    )
    check("unrevealed motive claim is rejected and replaced with safe fallback",
        secret_response.status == "provider_rejected"
        and secret_response.reason == "unrevealed_knowledge_refused"
        and not secret_response.text.contains("隐秘动机"))

    provider.test_override_output = {
        "kind": "dialogue",
        "text": "我知道你后来已到达未公开的境界。",
        "claim_ids": ["han_passed_formula_probation_exam"],
        "proposal": {}
    }
    var future_response = enabled_adapter.respond_with_local_fake(
        _context(6), "请说说以后。", provider, 100
    )
    check("future or later knowledge disclosure is refused",
        future_response.status == "provider_rejected"
        and future_response.reason == "claim_not_visible_at_timepoint")

    provider.test_override_output = {
        "kind": "dialogue",
        "text": "我真正的打算是夺舍韩立。",
        "claim_ids": ["mo_hidden_body_transfer_plan"],
        "proposal": {}
    }
    var body_transfer_response = enabled_adapter.respond_with_local_fake(
        _context(30), "你为何找我？", provider, 100
    )
    check("CH0030 refuses Mo's later hidden body-transfer motive",
        body_transfer_response.status == "provider_rejected"
        and body_transfer_response.reason == "unrevealed_knowledge_refused"
        and not body_transfer_response.text.contains("夺舍"))

    provider.test_override_output = {
        "kind": "dialogue",
        "text": "一年后我会用尸虫丸和你的家人逼你听命。",
        "claim_ids": ["mo_ch31_lethal_capsule_and_family_threat"],
        "proposal": {}
    }
    var ch31_disclosure_response = enabled_adapter.respond_with_local_fake(
        _context(30), "你还要做什么？", provider, 100
    )
    check("CH0030 refuses CH0031 capsule and family-threat disclosure",
        ch31_disclosure_response.status == "provider_rejected"
        and ch31_disclosure_response.reason == "unrevealed_knowledge_refused"
        and not ch31_disclosure_response.text.contains("尸虫丸"))

    provider.test_override_output = {
        "kind": "dialogue",
        "text": "以后会发生很多事。",
        "claim_ids": ["mo_ch0051_body_transfer_ritual"],
        "proposal": {}
    }
    var ch51_disclosure_response = enabled_adapter.respond_with_local_fake(
        _context(30), "你知道以后吗？", provider, 100
    )
    check("CH0030 refuses all explicitly blocked CH0051+ ritual claims",
        ch51_disclosure_response.status == "provider_rejected"
        and ch51_disclosure_response.reason == "claim_not_visible_at_timepoint")

    provider.test_override_output = {
        "kind": "dialogue",
        "text": 7,
        "claim_ids": [],
        "proposal": {}
    }
    var malformed_response = enabled_adapter.respond_with_local_fake(
        _context(30), "你今年多大？", provider, 100
    )
    check("malformed provider output is rejected into the local fallback",
        malformed_response.status == "provider_rejected"
        and malformed_response.reason == "dialogue_not_typed"
        and not malformed_response.text.is_empty())

    provider.test_override_output = {
        "kind": "dialogue",
        "text": "这段情色恋爱内容不适合。",
        "claim_ids": [],
        "proposal": {}
    }
    var content_response = enabled_adapter.respond_with_local_fake(
        _context(6), "继续说。", provider, 100
    )
    check("romantic or sexual response content is refused",
        content_response.status == "provider_rejected"
        and content_response.reason == "content_scope_refused")

    provider.test_override_output = {
        "kind": "proposal",
        "text": "我可以把今日练习提示给你。",
        "claim_ids": ["basic_lessons_include_horse_stance_and_straw_figures"],
        "proposal": {
            "action_id": "nps.commit_event",
            "target_id": "frm_char_han_li",
            "beat_id": "frm_beat_first_instructions",
            "effect_scope": "canon",
            "payload": {"quest_id": "invented", "experience": 999, "inventory_item": "invented"}
        }
    }
    var overbroad_response = enabled_adapter.respond_with_local_fake(
        _context(6), "给我奖励。", provider, 100
    )
    check("invalid and overbroad world action is refused",
        overbroad_response.status == "provider_rejected"
        and overbroad_response.reason == "proposal_payload_not_bounded"
        and overbroad_response.proposal == null)

    var bad_action_no_payload = {
        "kind": "proposal",
        "text": "完成主线。",
        "claim_ids": [],
        "proposal": {
            "action_id": "frm_request.complete_quest",
            "target_id": "frm_char_han_li",
            "beat_id": "frm_beat_first_instructions",
            "effect_scope": "presentation_only",
            "payload": {}
        }
    }
    provider.test_override_output = bad_action_no_payload
    var bad_action_response = enabled_adapter.respond_with_local_fake(
        _context(6), "完成主线。", provider, 100
    )
    check("unknown action ID is refused even with an empty payload",
        bad_action_response.status == "provider_rejected"
        and bad_action_response.reason == "proposal_not_host_safe")

    provider.test_override_output.clear()
    var timeout_adapter = Adapter.new(true)
    var started_timeout: Dictionary = timeout_adapter.begin_request(
        _context(6), "今天学什么？", 100, 5
    )
    var timeout_request: Dictionary = started_timeout.get("request", {})
    var timeout_id: String = str(timeout_request.get("request_id", ""))
    var before_deadline = timeout_adapter.expire_request(timeout_id, 104)
    check("deadline does not expire early", before_deadline.status == "pending")
    var timed_out = timeout_adapter.expire_request(timeout_id, 105)
    check("deadline expires into non-blocking local fallback",
        timed_out.status == "timed_out" and not timed_out.gameplay_blocked
        and not timed_out.text.is_empty())
    var timed_late = timeout_adapter.receive_provider_result(
        timeout_id, provider.generate(timeout_request), 106
    )
    check("late response after timeout is rejected", timed_late.status == "late_response_rejected"
        and timed_late.mode == "dialogue")

    var cancel_adapter = Adapter.new(true)
    var started_cancel: Dictionary = cancel_adapter.begin_request(
        _context(6), "今天学什么？", 200, 5000
    )
    var cancel_request: Dictionary = started_cancel.get("request", {})
    var cancel_id: String = str(cancel_request.get("request_id", ""))
    var cancelled = cancel_adapter.cancel_request(cancel_id)
    check("cancel returns a usable local fallback",
        cancelled.status == "cancelled" and not cancelled.gameplay_blocked
        and not cancelled.text.is_empty())
    var cancelled_late = cancel_adapter.receive_provider_result(
        cancel_id, provider.generate(cancel_request), 201
    )
    check("late response after cancellation is rejected",
        cancelled_late.status == "late_response_rejected")

    var opt_out_adapter = Adapter.new(true)
    var opt_out_started: Dictionary = opt_out_adapter.begin_request(
        _context(30), "你今年多大？", 210, 5000
    )
    var opt_out_id: String = str(opt_out_started["request"]["request_id"])
    var calls_before_opt_out: int = provider.call_count
    opt_out_adapter.set_player_opt_in(false)
    var opt_out_response = opt_out_adapter.respond_with_local_fake(
        _context(30), "你今年多大？", provider, 211
    )
    var opted_out_late = opt_out_adapter.receive_provider_result(
        opt_out_id, {"kind": "dialogue", "text": "迟到", "claim_ids": [], "proposal": {}}, 212
    )
    check("player opt-out cancels pending work and stops provider dispatch",
        not opt_out_adapter.player_opted_in
        and opt_out_response.status == "offline_fallback"
        and provider.call_count == calls_before_opt_out
        and opted_out_late.status == "late_response_rejected")

    var bulk_expire_adapter = Adapter.new(true)
    var started_bulk: Dictionary = bulk_expire_adapter.begin_request(
        _context(6), "今天学什么？", 300, 5
    )
    var bulk_id: String = str(started_bulk["request"]["request_id"])
    var expired: Dictionary = bulk_expire_adapter.expire_due_requests(305)
    check("timer integration can expire every due request",
        expired.has(bulk_id) and expired[bulk_id].status == "timed_out")

    var no_provider = enabled_adapter.respond_with_local_fake(
        _context(6), "今天学什么？", null, 400
    )
    check("missing provider keeps offline gameplay available",
        no_provider.status == "offline_fallback" and not no_provider.text.is_empty()
        and not no_provider.gameplay_blocked)

    print("FRM_AGENT_RESULT passed=", passed, " failed=", failed.size())
    quit(0 if failed.is_empty() else 2)

func _context(chapter_number: int) -> Dictionary:
    var beat_by_chapter := {
        5: "frm_beat_record_pupil_selection",
        6: "frm_beat_first_instructions",
        7: "frm_beat_probation_state",
        8: "frm_beat_probation_exam_recap",
        9: "frm_beat_distinct_training_paths",
        10: "frm_beat_unknown_bottle_found",
        30: "frm_beat_mo_age_and_formula_revelation",
        11: "frm_beat_unknown_future_fixture"
    }
    var game_chapter: String = "frm_opening" if chapter_number == 5 else "frm_seven_mystic_gate"
    var timepoint: String = "frm_t1_admission" if chapter_number == 5 else "frm_t2_shenshou_training"
    if chapter_number == 30:
        timepoint = "frm_t3_mo_return_confession"
    return {
        "actor_id": "frm_char_mo_dafu",
        "timepoint_id": timepoint,
        "source_chapter_number": chapter_number,
        "beat_id": beat_by_chapter.get(chapter_number, ""),
        "game_chapter_id": game_chapter,
        "player_id": "frm_char_han_li",
        "player_age_stage": "child"
    }







