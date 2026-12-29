extends RefCounted
## Reconcile already committed Host events into existing campaign progress.

static func sync(campaign: FRMCampaignState, host_committed: Callable) -> void:
	var chapter_to_promote := ""
	if host_committed.call("frm_event_li_chang_treatment", "frm.story.li_chang_treatment.completed"):
		if not campaign.has_flag("frm_elder_treatment_started"):
			campaign.set_flag("frm_elder_treatment_started")
		if not campaign.has_flag("frm_li_chang_treatment_completed"):
			campaign.set_flag("frm_li_chang_treatment_completed")
		if not campaign.has_flag("frm_wind_art_training_completed"):
			chapter_to_promote = "u4_frm_gc_li_chang_treatment"
	if host_committed.call("frm_event_wind_art_training", "frm.story.wind_art_training.completed") and campaign.has_flag("frm_li_chang_treatment_completed"):
		var first_training_receipt := not campaign.has_flag("frm_wind_art_training_completed")
		for flag_id: String in ["frm_wind_art_training_completed", "frm_wind_art_unlocked", "frm_luo_yan_step_unlocked", "frm_fireball_unlocked"]:
			if not campaign.has_flag(flag_id):
				campaign.set_flag(flag_id)
		if campaign.protagonist_age_min <= 18 and campaign.protagonist_age_max <= 18 \
			and (campaign.protagonist_age_min != 18 or campaign.protagonist_age_max != 18):
			campaign.set_protagonist_age_range(18, 18)
		if campaign.changchun_gong_layer < 8:
			campaign.set_changchun_gong_layer(8)
		if first_training_receipt:
			var player: PlayerEntity = Globals.get_player(1)
			if player != null:
				player.mana = player.max_mana
				player.stamina = player.max_stamina
		if not campaign.has_flag("frm_caixia_infiltration_started"):
			chapter_to_promote = "u4_frm_gc_caixia_conflict"
	if host_committed.call("frm_event_caixia_raid", "frm.story.caixia_raid.completed") and campaign.has_flag("frm_caixia_infiltration_started"):
		for flag_id: String in ["frm_caixia_scouting_completed", "frm_caixia_mechanism_observed", "frm_caixia_raid_completed"]:
			if not campaign.has_flag(flag_id):
				campaign.set_flag(flag_id)
		chapter_to_promote = "u4_frm_gc_return_home"
	if host_committed.call("frm_event_frm_return_home", "frm.story.frm_return_home.completed") and campaign.has_flag("frm_seven_xuan_departure_started"):
		if not campaign.has_flag("frm_return_home_completed"):
			campaign.set_flag("frm_return_home_completed")
		chapter_to_promote = "u4_frm_gc_return_home"
	if not chapter_to_promote.is_empty():
		var current_chapter_rank := FRMCampaignState.CHAPTER_IDS.find(campaign.chapter_id)
		var target_chapter_rank := FRMCampaignState.CHAPTER_IDS.find(chapter_to_promote)
		if target_chapter_rank > current_chapter_rank:
			campaign.set_chapter(chapter_to_promote)
