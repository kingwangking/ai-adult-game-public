extends SceneTree
## Integrator-owned migration and bounds checks for the FRM save projection.

const CampaignState = preload("res://scripts/frm/frm_campaign_state.gd")
var passed := 0
var failed: Array[String] = []

func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_STATE_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_STATE_FAIL " + label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var state := CampaignState.new()
	root.add_child(state)
	await process_frame
	check("all author-approved flags are unique", CampaignState.FLAG_IDS.size() == CampaignState.FLAG_IDS.duplicate().size())
	check("CH0067-69 medical/spell observation fields are reserved",
		CampaignState.FLAG_IDS.has("frm_fireball_partial_success")
		and CampaignState.FLAG_IDS.has("frm_eye_sight_partial_success")
		and CampaignState.FLAG_IDS.has("frm_other_intro_spells_unlearned")
		and CampaignState.FLAG_IDS.has("frm_poisoned_elder_call_received")
		and CampaignState.FLAG_IDS.has("frm_elder_treatment_started")
		and CampaignState.FLAG_IDS.has("frm_li_girl_observed"))
	check("U4 treatment, cultivation and return flags are whitelisted",
		CampaignState.FLAG_IDS.has("frm_li_chang_treatment_completed")
		and CampaignState.FLAG_IDS.has("frm_wind_art_training_completed")
		and CampaignState.FLAG_IDS.has("frm_wind_art_used")
		and CampaignState.FLAG_IDS.has("frm_luo_yan_step_used")
		and CampaignState.FLAG_IDS.has("frm_fireball_close_contact_used")
		and CampaignState.FLAG_IDS.has("frm_caixia_raid_completed")
		and CampaignState.FLAG_IDS.has("frm_return_home_completed"))
	check("CH0010 Peak observation progress uses a saved Host-approved flag",
		CampaignState.FLAG_IDS.has("frm_wanted_weapon_lessons")
		and CampaignState.FLAG_IDS.has("frm_mo_refused_weapon_lessons")
		and CampaignState.FLAG_IDS.has("frm_zhang_tie_observed_bout"))
	check("new story chapter IDs are reserved", state.set_chapter("u3_frm_gc_bottle_anomaly")
		and state.set_chapter("u3_frm_gc_valley_physician")
		and state.set_chapter("u4_frm_gc_li_chang_treatment")
		and state.set_chapter("u4_frm_gc_caixia_conflict")
		and state.set_chapter("u4_frm_gc_return_home"))
	check("unknown chapter IDs remain rejected", not state.set_chapter("u4_frm_gc_future"))

	var legacy := CampaignState.new()
	root.add_child(legacy)
	await process_frame
	legacy.receive_data({
		"schema_version": 1,
		"chapter_id": "frm_seven_mystic_gate",
		"flags": {"frm_formula_instruction": true, "frm_formula_exam_passed": true},
		"formula_sessions": 4,
		"last_map_id": "u3_frm_map_hidden_pool",
		"revision": 12
	})
	check("schema 1 saves migrate without losing opening progress", legacy.chapter_id == "frm_seven_mystic_gate"
		and legacy.has_flag("frm_formula_instruction") and legacy.has_flag("frm_formula_exam_passed")
		and legacy.formula_sessions == 4)
	check("schema 1 migration defaults new arc fields safely", legacy.protagonist_age_min == 10
		and legacy.protagonist_age_max == 10 and legacy.changchun_gong_layer == 0
		and not legacy.has_flag("frm_bottle_sealed_examined"))
	check("U3 hidden-map IDs survive save migration", legacy.last_map_id == "u3_frm_map_hidden_pool")
	var schema_two := CampaignState.new()
	root.add_child(schema_two)
	await process_frame
	schema_two.receive_data({
		"schema_version": 2,
		"chapter_id": "u3_frm_gc_valley_physician",
		"flags": {"frm_six_months_later": true, "frm_medical_duties_taken": true},
		"protagonist_age_min": 16,
		"protagonist_age_max": 17,
		"changchun_gong_layer": 6,
		"last_map_id": "u3_frm_map_li_chang_courtyard"
	})
	check("schema 2 U3 saves migrate without changing age, layer or map",
		schema_two.chapter_id == "u3_frm_gc_valley_physician"
		and schema_two.protagonist_age_min == 16 and schema_two.protagonist_age_max == 17
		and schema_two.changchun_gong_layer == 6
		and schema_two.last_map_id == "u3_frm_map_li_chang_courtyard"
		and not schema_two.has_flag("frm_wind_art_training_completed"))
	var bottle_save := CampaignState.new()
	root.add_child(bottle_save)
	await process_frame
	bottle_save.receive_data({
		"schema_version": CampaignState.SCHEMA_VERSION,
		"chapter_id": "u3_frm_gc_bottle_anomaly",
		"flags": {"frm_green_bottle_found": true, "frm_bottle_sealed_examined": true},
		"protagonist_age_min": 10,
		"protagonist_age_max": 10
	})
	check("older sealed-bottle saves normalize exact opening age to the source-bounded range",
		bottle_save.protagonist_age_min == 10 and bottle_save.protagonist_age_max == 13)
	var invalid_peak_observation := CampaignState.new()
	root.add_child(invalid_peak_observation)
	await process_frame
	invalid_peak_observation.receive_data({
		"schema_version": CampaignState.SCHEMA_VERSION,
		"chapter_id": "u3_frm_gc_bottle_anomaly",
		"flags": {"frm_zhang_tie_observed_bout": true}
	})
	check("invalid Peak observation is removed when the saved Mo refusal prerequisite is absent",
		not invalid_peak_observation.has_flag("frm_mo_refused_weapon_lessons")
		and not invalid_peak_observation.has_flag("frm_zhang_tie_observed_bout"))

	check("source age range can advance to fourteen", state.set_protagonist_age_range(14, 14))
	check("source age cannot regress", not state.set_protagonist_age_range(10, 10))
	check("inexact source age can remain a range", state.set_protagonist_age_range(16, 17))
	check("impossible age range is rejected", not state.set_protagonist_age_range(17, 16))
	check("layer progression advances only monotonically", state.set_changchun_gong_layer(3)
		and state.set_changchun_gong_layer(4) and not state.set_changchun_gong_layer(3)
		and not state.set_changchun_gong_layer(13))
	check("bottle night counter is gated and bounded", state.add_bottle_night_observed() == 0)
	state.set_flag("frm_bottle_sealed_examined")
	state.set_flag("frm_four_years_later")
	for index in 9:
		state.add_bottle_night_observed()
	check("bottle night counter clamps at the observed source maximum", state.bottle_nights_observed == 8)
	check("sparring replay counter requires authored practice", state.add_li_sparring_replay() == 0)
	state.set_flag("frm_li_practice_unlocked")
	for index in 9:
		state.add_li_sparring_replay()
	check("sparring replay count is bounded and noncanonical", state.li_sparring_replays == 8)
	check("Mo encounter phase needs an authored start flag", not state.set_mo_encounter_phase(1))
	state.set_flag("frm_mo_encounter_started")
	check("Mo encounter phase is monotonic and bounded", state.set_mo_encounter_phase(1)
		and state.set_mo_encounter_phase(10) and not state.set_mo_encounter_phase(9)
		and not state.set_mo_encounter_phase(11))

	var stored: Dictionary = state.get_data()
	var restored := CampaignState.new()
	root.add_child(restored)
	await process_frame
	restored.receive_data(stored)
	check("schema 3 round-trips ages, layers, bounded counters, chapter and flags",
		int(stored.get("schema_version", 0)) == CampaignState.SCHEMA_VERSION
		and restored.chapter_id == "u4_frm_gc_return_home"
		and restored.protagonist_age_min == 16 and restored.protagonist_age_max == 17
		and restored.changchun_gong_layer == 4 and restored.bottle_nights_observed == 8
		and restored.li_sparring_replays == 8 and restored.mo_encounter_phase == 10
		and restored.has_flag("frm_bottle_sealed_examined"))
	var progression := CampaignState.new()
	root.add_child(progression)
	await process_frame
	progression.receive_data({
		"schema_version": 3,
		"chapter_id": "u4_frm_gc_return_home",
		"flags": {
			"frm_elder_treatment_started": true,
			"frm_li_chang_treatment_completed": true,
			"frm_wind_art_training_completed": true,
			"frm_wind_art_unlocked": true,
			"frm_luo_yan_step_unlocked": true,
			"frm_fireball_unlocked": true,
			"frm_wind_art_used": true,
			"frm_luo_yan_step_used": true,
			"frm_fireball_close_contact_used": true,
			"frm_caixia_infiltration_started": true,
			"frm_caixia_raid_completed": true,
			"frm_seven_xuan_departure_started": true,
			"frm_return_home_completed": true
		},
		"protagonist_age_min": 18,
		"protagonist_age_max": 18,
		"changchun_gong_layer": 8
	})
	check("U4 complete arc is accepted only with prerequisite facts and layer-eight checkpoint",
		progression.chapter_id == "u4_frm_gc_return_home"
		and progression.protagonist_age_min == 18 and progression.protagonist_age_max == 18
		and progression.changchun_gong_layer == 8
		and progression.has_flag("frm_li_chang_treatment_completed")
		and progression.has_flag("frm_caixia_raid_completed")
		and progression.has_flag("frm_return_home_completed"))
	var forged := CampaignState.new()
	root.add_child(forged)
	await process_frame
	forged.receive_data({
		"schema_version": 3,
		"flags": {"frm_wind_art_training_completed": true, "frm_caixia_infiltration_started": true,
			"frm_caixia_raid_completed": true, "frm_return_home_completed": true},
		"protagonist_age_min": 18, "protagonist_age_max": 18, "changchun_gong_layer": 8
	})
	check("forged U4 progression is stripped when treatment and all three skill uses are missing",
		not forged.has_flag("frm_wind_art_training_completed")
		and not forged.has_flag("frm_caixia_infiltration_started")
		and not forged.has_flag("frm_caixia_raid_completed")
		and not forged.has_flag("frm_return_home_completed"))
	check("pre-receipt U4 save growth is normalized to the last committed age/layer checkpoint",
		forged.protagonist_age_min == 17 and forged.protagonist_age_max == 17
		and forged.changchun_gong_layer == 6)

	print("FRM_STATE_RESULT passed=", passed, " failed=", failed.size())
	quit(0 if failed.is_empty() else 2)
