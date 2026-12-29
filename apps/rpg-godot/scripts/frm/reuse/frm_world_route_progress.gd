extends RefCounted
## Route progression decisions and reversible campaign staging for FRM worlds.
## Scene loading, Host fact reads, signals, input and Save writes stay with caller.

static func is_open(gate: String, campaign: FRMCampaignState,
		host_event_gate_open: Callable, host_story_event_committed: Callable) -> bool:
	if campaign == null or not is_instance_valid(campaign):
		return false
	match gate:
		"village_departure":
			return campaign.has_flag("frm_gathered_firewood") and campaign.has_flag("frm_gathered_red_berries") and campaign.has_flag("frm_spoke_with_family") and campaign.has_flag("frm_third_uncle_visit") and _call_gate(host_event_gate_open, "frm_event_departure_from_home", "frm.story.departure.completed")
		"qixuan_escort": return campaign.has_flag("frm_qingniu_rest") and campaign.has_flag("frm_wang_hufa_escort")
		"record_disciple": return campaign.has_flag("frm_record_disciple") and _call_gate(host_event_gate_open, "frm_event_qixuan_admission_trial", "frm.story.qixuan_named_disciple.placed")
		"red_water_peak": return campaign.has_flag("frm_first_layer_passed") and not campaign.has_flag("frm_four_years_later")
		"return_to_valley": return true
		"four_year_return": return campaign.has_flag("frm_four_years_later")
		"li_threat_survived": return campaign.has_flag("frm_li_threat_survived")
		"hidden_pool": return campaign.has_flag("frm_mo_confession_heard") and campaign.has_flag("frm_corpse_insect_threat") and campaign.has_flag("frm_antidote_test_failed")
		"pool_to_valley": return true
		"hidden_ravine": return campaign.has_flag("frm_li_practice_unlocked") and campaign.has_flag("frm_manuals_studied") and campaign.has_flag("frm_fifth_layer_reached") and campaign.has_flag("frm_spies_reported_to_li")
		"mo_confrontation": return campaign.has_flag("frm_luo_yan_step_practiced") and campaign.has_flag("frm_sixth_layer_reached")
		"stable_valley_return": return campaign.has_flag("frm_ritual_room_destroyed") and campaign.has_flag("frm_quhun_named") and campaign.has_flag("frm_yu_dead")
		"poisoned_elder_call": return campaign.has_flag("frm_six_months_later") and campaign.has_flag("frm_medical_duties_taken") and campaign.has_flag("frm_valley_bell_rule_set") and not campaign.has_flag("frm_poisoned_elder_call_received")
		"return_from_treatment": return _call_gate(host_story_event_committed, "frm_event_li_chang_treatment", "frm.story.li_chang_treatment.completed")
		"caixia_infiltration": return campaign.has_flag("frm_wind_art_training_completed") and campaign.has_flag("frm_wind_art_used") and campaign.has_flag("frm_luo_yan_step_used") and campaign.has_flag("frm_fireball_close_contact_used")
		"leave_seven_xuan": return _call_gate(host_story_event_committed, "frm_event_caixia_raid", "frm.story.caixia_raid.completed")
		"u4_return_to_village":
			return campaign.chapter_id == "u4_frm_gc_return_home" \
				and campaign.has_flag("frm_seven_xuan_departure_started") \
				and _call_gate(host_story_event_committed, "frm_event_caixia_raid", "frm.story.caixia_raid.completed")
	return false

static func gate_copy(gate: String) -> String:
	match gate:
		"village_departure": return "先完成采集、回家与家人说话，并等三叔来访。"
		"qixuan_escort": return "先在客店安顿，再与王护法会合。"
		"record_disciple": return "先完成试路；韩立与张铁未能赶在正午前登顶，之后才被留作记名弟子。"
		"red_water_peak": return "先通过口诀考校，并完成第一层的医理/口诀练习。"
		"four_year_return": return "先完成小瓶的夜间观察，再沿山路前往弟子聚集处。"
		"li_threat_survived": return "先旁观两场比试，再找到并救治溪边的厉飞雨；遭到刀锋威胁时韩立不会还手。"
		"hidden_pool": return "先经历墨大夫的身份说明与虫丸胁迫，再确认其声称的解药无效。"
		"hidden_ravine": return "先完成与厉飞雨的私下练习、手册研读、数月练习，并报告可疑人物。"
		"mo_confrontation": return "先在荆棘沟完成数月特训；对抗结果不会改变。"
		"stable_valley_return": return "先完成余子童事件、读信、处理铁奴并毁掉密室；之后才到六个月后的神手谷状态。"
		"poisoned_elder_call": return "先完成六个月后的医者职责与谷口敲钟规则。"
		"return_from_treatment": return "先完成李长老的救治。"
		"caixia_infiltration": return "先完成术法训练，并试用御风诀、罗烟步与近身火弹术。"
		"leave_seven_xuan": return "先完成夜间侦察，再沿山路离开七玄门。"
	return "当前路线暂未开放。"

static func snapshot(gate: String, campaign: FRMCampaignState) -> Dictionary:
	if campaign == null or not is_instance_valid(campaign):
		return {}
	var result := {"last_map_id": campaign.last_map_id, "revision": campaign.revision}
	match gate:
		"stable_valley_return":
			result["flag_id"] = "frm_six_months_later"
			result["flag_value"] = campaign.has_flag("frm_six_months_later")
			result["chapter_id"] = campaign.chapter_id
			result["protagonist_age_min"] = campaign.protagonist_age_min
			result["protagonist_age_max"] = campaign.protagonist_age_max
			result["changchun_gong_layer"] = campaign.changchun_gong_layer
		"poisoned_elder_call":
			result["flag_id"] = "frm_poisoned_elder_call_received"
			result["flag_value"] = campaign.has_flag("frm_poisoned_elder_call_received")
		"return_from_treatment":
			result["chapter_id"] = campaign.chapter_id
		"caixia_infiltration":
			result["flag_id"] = "frm_caixia_infiltration_started"
			result["flag_value"] = campaign.has_flag("frm_caixia_infiltration_started")
			result["chapter_id"] = campaign.chapter_id
		"leave_seven_xuan":
			result["flag_id"] = "frm_seven_xuan_departure_started"
			result["flag_value"] = campaign.has_flag("frm_seven_xuan_departure_started")
			result["chapter_id"] = campaign.chapter_id
	return result

static func stage(gate: String, campaign: FRMCampaignState, current_map_id: String,
		host_story_event_committed: Callable, snapshot: Dictionary) -> void:
	if campaign == null or not is_instance_valid(campaign) or snapshot.is_empty():
		return
	match gate:
		"stable_valley_return":
			if not campaign.has_flag("frm_six_months_later"):
				campaign.set_flag("frm_six_months_later")
				if campaign.has_method("set_protagonist_age_range"):
					campaign.call("set_protagonist_age_range", 16, 17)
				if campaign.has_method("set_changchun_gong_layer"):
					campaign.call("set_changchun_gong_layer", 6)
				campaign.set_chapter("u3_frm_gc_valley_physician")
		"poisoned_elder_call":
			campaign.set_flag("frm_poisoned_elder_call_received")
		"return_from_treatment":
			campaign.set_chapter("u4_frm_gc_li_chang_treatment")
		"caixia_infiltration":
			if not campaign.has_flag("frm_caixia_infiltration_started"):
				campaign.set_flag("frm_caixia_infiltration_started")
			if not _call_gate(host_story_event_committed, "frm_event_caixia_raid", "frm.story.caixia_raid.completed"):
				campaign.set_chapter("u4_frm_gc_caixia_conflict")
		"leave_seven_xuan":
			if not campaign.has_flag("frm_seven_xuan_departure_started"):
				campaign.set_flag("frm_seven_xuan_departure_started")
			if FRMCampaignState.CHAPTER_IDS.find(campaign.chapter_id) < FRMCampaignState.CHAPTER_IDS.find("u4_frm_gc_return_home"):
				campaign.set_chapter("u4_frm_gc_return_home")
	campaign.last_map_id = current_map_id
	snapshot["staged_revision_delta"] = campaign.revision - int(snapshot["revision"])

static func rollback_failed_transfer(campaign: FRMCampaignState, snapshot: Dictionary) -> bool:
	if campaign == null or not is_instance_valid(campaign) or snapshot.is_empty():
		return false
	campaign.last_map_id = str(snapshot.get("last_map_id", campaign.last_map_id))
	if snapshot.has("flag_id"):
		campaign.flags[str(snapshot["flag_id"])] = bool(snapshot.get("flag_value", false))
	if snapshot.has("chapter_id"):
		campaign.chapter_id = str(snapshot["chapter_id"])
	if snapshot.has("protagonist_age_min"):
		campaign.protagonist_age_min = int(snapshot["protagonist_age_min"])
		campaign.protagonist_age_max = int(snapshot["protagonist_age_max"])
	if snapshot.has("changchun_gong_layer"):
		campaign.changchun_gong_layer = int(snapshot["changchun_gong_layer"])
	campaign.revision = maxi(campaign.revision - int(snapshot.get("staged_revision_delta", 0)), 0)
	return true

static func _call_gate(callback: Callable, event_id: String, story_flag_id: String) -> bool:
	return callback.is_valid() and bool(callback.call(event_id, story_flag_id))
