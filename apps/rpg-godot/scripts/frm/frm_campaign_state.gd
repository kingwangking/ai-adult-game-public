class_name FRMCampaignState
extends Node
## Chapter-scoped progression saved by the existing DataManager node serializer.
## Canon flags describe source-backed story state; counters are gameplay adaptations.

const SCHEMA_VERSION := 3
const FLAG_IDS := [
	"frm_gathered_firewood", "frm_gathered_red_berries", "frm_spoke_with_family",
	"frm_third_uncle_visit", "frm_qingniu_rest", "frm_wang_hufa_escort",
	"frm_gate_briefing", "frm_bamboo_slope", "frm_rock_face", "frm_rope_climb",
	"frm_record_disciple", "frm_shenshou_arrival", "frm_zhang_tie_meal",
	"frm_mo_medicine_instruction", "frm_gathered_herbs", "frm_medicine_studied", "frm_basic_dummy_practice",
	"frm_formula_instruction", "frm_formula_exam_passed", "frm_formal_disciple",
	"frm_first_layer_passed", "frm_wanted_weapon_lessons", "frm_mo_refused_weapon_lessons", "frm_zhang_tie_observed_bout",
	"frm_green_bottle_found", "frm_peak_foot_injury", "frm_chapter_one_complete",
	"frm_chapter_two_complete", "frm_straw_practice_gear_owned", "frm_straw_practice_gear_removed",
	"frm_training_dummy_unlocked", "frm_xp_village_awarded", "frm_xp_trial_awarded",
	"frm_xp_dummy_awarded", "frm_xp_herbs_awarded", "frm_xp_exam_awarded",
	"frm_xp_first_layer_awarded", "frm_xp_peak_awarded",
	"frm_bottle_sealed_examined", "frm_bottle_green_drop_seen", "frm_four_years_later",
	"frm_spectated_wang_bout", "frm_spectated_li_bout", "frm_li_stream_found",
	"frm_li_medical_aid", "frm_li_threat_survived", "frm_rabbit_test_failed",
	"frm_herbs_matured", "frm_bottle_cycle_confirmed", "frm_fourth_layer_reached",
	"frm_mo_confession_heard", "frm_corpse_insect_threat", "frm_antidote_test_failed",
	"frm_li_practice_unlocked", "frm_manuals_studied", "frm_fifth_layer_reached",
	"frm_luo_yan_step_practiced", "frm_sixth_layer_reached", "frm_mo_encounter_started",
	"frm_mo_encounter_exhaustion", "frm_mo_left_hand_numb", "frm_mo_spike_grazed",
	"frm_iron_slave_captured_han", "frm_ritual_talisman_bound", "frm_mo_transfer_failed",
	"frm_mo_dead", "frm_yu_poisoned", "frm_yu_dead", "frm_yu_memory_limit_known",
	"frm_mo_letter_read", "frm_capsule_poison_revealed", "frm_iron_slave_bound",
	"frm_quhun_named", "frm_ritual_room_destroyed", "frm_six_months_later",
	"frm_medical_duties_taken", "frm_last_two_layers_found", "frm_private_valley_granted",
	"frm_maid_offer_refused", "frm_valley_bell_rule_set",
	"frm_spies_reported_to_li", "frm_mo_transfer_aftermath_event_requested",
	"frm_fireball_partial_success", "frm_eye_sight_partial_success",
	"frm_other_intro_spells_unlearned", "frm_poisoned_elder_call_received",
	"frm_elder_treatment_started", "frm_li_girl_observed",
	"frm_li_chang_treatment_completed", "frm_wind_art_training_completed",
	"frm_wind_art_unlocked", "frm_fireball_unlocked", "frm_luo_yan_step_unlocked",
	"frm_wind_art_used", "frm_luo_yan_step_used", "frm_fireball_close_contact_used",
	"frm_caixia_infiltration_started", "frm_caixia_scouting_completed",
	"frm_caixia_mechanism_observed", "frm_caixia_raid_completed",
	"frm_seven_xuan_departure_started", "frm_return_home_completed"
]
const CHAPTER_IDS := [
	"frm_opening", "frm_seven_mystic_gate", "u3_frm_gc_bottle_anomaly",
	"u3_frm_gc_four_year_return", "u3_frm_gc_hidden_preparation",
	"u3_frm_gc_mo_confrontation", "u3_frm_gc_valley_physician",
	"u4_frm_gc_li_chang_treatment", "u4_frm_gc_caixia_conflict", "u4_frm_gc_return_home"
]

var chapter_id := "frm_opening"
var flags: Dictionary = {}
var formula_sessions := 0
var last_map_id := "frm_map_rural_village"
var revision := 0
## Source-backed age is stored as a range when the novel is not exact.
var protagonist_age_min := 10
var protagonist_age_max := 10
var changchun_gong_layer := 0
var bottle_nights_observed := 0
## Cosmetic replay counter only; the source gives no exact bout count.
var li_sparring_replays := 0
var mo_encounter_phase := 0
## Bounded opening-module Explore state, independent of later bottle abilities.
var opening_ch10_bottle_state: String = "none"
var opening_ch10_observations: Dictionary = {}

func set_opening_ch10_bottle_state(value: String) -> bool:
	var sequence := ["none", "kicked", "picked", "examined", "stowed", "closed"]
	var before := sequence.find(opening_ch10_bottle_state)
	var after := sequence.find(value)
	if before < 0 or after < 0 or after < before or after > before + 1:
		return false
	if value == "examined" and not (opening_ch10_observations.get("inspect", false) \
		and opening_ch10_observations.get("shake", false) and opening_ch10_observations.get("cap", false)):
		return false
	if value != opening_ch10_bottle_state:
		opening_ch10_bottle_state = value
		revision += 1
	return true

func set_opening_ch10_observations(value: Dictionary) -> bool:
	if opening_ch10_bottle_state not in ["picked", "examined", "stowed", "closed"]:
		return false
	var changed := opening_ch10_observations.duplicate()
	for key in value:
		if key not in ["inspect", "shake", "cap"] or not value[key] is bool:
			return false
		if value[key]:
			changed[key] = true
	if changed != opening_ch10_observations:
		opening_ch10_observations = changed
		revision += 1
	return true

func _ready() -> void:
	add_to_group("save")
	for flag_id in FLAG_IDS:
		flags[flag_id] = false

func has_flag(flag_id: String) -> bool:
	return bool(flags.get(flag_id, false))

func set_flag(flag_id: String, value := true) -> bool:
	if not flag_id in FLAG_IDS:
		push_warning("Unknown FRM progression flag rejected: %s" % flag_id)
		return false
	flags[flag_id] = value
	revision += 1
	return true

func add_formula_session() -> int:
	if not has_flag("frm_formula_instruction") or has_flag("frm_formula_exam_passed"):
		return formula_sessions
	formula_sessions = mini(formula_sessions + 1, 4)
	revision += 1
	return formula_sessions

func set_chapter(value: String) -> bool:
	if not value in CHAPTER_IDS:
		push_warning("Unknown FRM chapter rejected: %s" % value)
		return false
	chapter_id = value
	revision += 1
	return true

func set_protagonist_age_range(minimum: int, maximum: int) -> bool:
	if minimum < protagonist_age_min or maximum < protagonist_age_max or maximum < minimum or maximum > 120:
		return false
	protagonist_age_min = minimum
	protagonist_age_max = maximum
	revision += 1
	return true

func set_changchun_gong_layer(value: int) -> bool:
	if value < 0 or value > 12 or value < changchun_gong_layer:
		return false
	changchun_gong_layer = value
	revision += 1
	return true

func add_bottle_night_observed() -> int:
	if not has_flag("frm_bottle_sealed_examined"):
		return bottle_nights_observed
	bottle_nights_observed = mini(bottle_nights_observed + 1, 8)
	revision += 1
	return bottle_nights_observed

func add_li_sparring_replay() -> int:
	if not has_flag("frm_li_practice_unlocked"):
		return li_sparring_replays
	li_sparring_replays = mini(li_sparring_replays + 1, 8)
	revision += 1
	return li_sparring_replays

func set_mo_encounter_phase(value: int) -> bool:
	if value < mo_encounter_phase or value < 0 or value > 10:
		return false
	if value > 0 and not has_flag("frm_mo_encounter_started"):
		return false
	mo_encounter_phase = value
	revision += 1
	return true

func get_data() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"chapter_id": chapter_id,
		"flags": flags.duplicate(true),
		"formula_sessions": formula_sessions,
		"last_map_id": last_map_id,
		"revision": revision,
		"protagonist_age_min": protagonist_age_min,
		"protagonist_age_max": protagonist_age_max,
		"changchun_gong_layer": changchun_gong_layer,
		"bottle_nights_observed": bottle_nights_observed,
		"li_sparring_replays": li_sparring_replays,
		"mo_encounter_phase": mo_encounter_phase,
		"opening_ch10_bottle_state": opening_ch10_bottle_state,
		"opening_ch10_observations": opening_ch10_observations.duplicate()
	}

func receive_data(data: Variant) -> void:
	if not data is Dictionary:
		return
	var schema := _saved_int(data, "schema_version", -1)
	if schema not in [1, 2, SCHEMA_VERSION]:
		return
	var received_chapter := str(data.get("chapter_id", ""))
	if received_chapter in CHAPTER_IDS:
		chapter_id = received_chapter
	var incoming_flags: Variant = data.get("flags", {})
	if incoming_flags is Dictionary:
		for flag_id in FLAG_IDS:
			if incoming_flags.has(flag_id) and incoming_flags[flag_id] is bool:
				flags[flag_id] = incoming_flags[flag_id]
	formula_sessions = clampi(_saved_int(data, "formula_sessions", 0), 0, 4)
	last_map_id = str(data.get("last_map_id", "frm_map_rural_village"))
	if not last_map_id.begins_with("frm_map_") and not last_map_id.begins_with("u3_frm_map_") and not last_map_id.begins_with("u4_frm_map_"):
		last_map_id = "frm_map_rural_village"
	revision = maxi(_saved_int(data, "revision", 0), 0)
	protagonist_age_min = clampi(_saved_int(data, "protagonist_age_min", 10), 10, 120)
	protagonist_age_max = clampi(_saved_int(data, "protagonist_age_max", protagonist_age_min), protagonist_age_min, 120)
	changchun_gong_layer = clampi(_saved_int(data, "changchun_gong_layer", 0), 0, 12)
	bottle_nights_observed = clampi(_saved_int(data, "bottle_nights_observed", 0), 0, 8)
	li_sparring_replays = clampi(_saved_int(data, "li_sparring_replays", 0), 0, 8)
	mo_encounter_phase = clampi(_saved_int(data, "mo_encounter_phase", 0), 0, 10)
	var received_bottle := str(data.get("opening_ch10_bottle_state", "none"))
	opening_ch10_bottle_state = received_bottle if received_bottle in ["none", "kicked", "picked", "examined", "stowed", "closed"] else "none"
	opening_ch10_observations = {}
	var observations: Variant = data.get("opening_ch10_observations", {})
	if observations is Dictionary and opening_ch10_bottle_state not in ["none", "kicked"]:
		for key in ["inspect", "shake", "cap"]:
			if observations.get(key, false) is bool and observations.get(key, false):
				opening_ch10_observations[key] = true
	if opening_ch10_bottle_state in ["examined", "stowed", "closed"] and opening_ch10_observations.size() != 3:
		opening_ch10_bottle_state = "picked"
	# Do not accept internally inconsistent or impossible progression from a save.
	if formula_sessions > 0 and not has_flag("frm_formula_instruction"):
		formula_sessions = 0
	if has_flag("frm_formula_exam_passed") and formula_sessions < 4:
		flags["frm_formula_exam_passed"] = false
	if has_flag("frm_first_layer_passed") and not has_flag("frm_formal_disciple"):
		flags["frm_first_layer_passed"] = false
	if has_flag("frm_zhang_tie_observed_bout") and not has_flag("frm_mo_refused_weapon_lessons"):
		flags["frm_zhang_tie_observed_bout"] = false
	if has_flag("frm_chapter_two_complete") and not has_flag("frm_green_bottle_found"):
		flags["frm_chapter_two_complete"] = false
	if has_flag("frm_bottle_green_drop_seen") and not has_flag("frm_bottle_sealed_examined"):
		flags["frm_bottle_green_drop_seen"] = false
	# The source only calls Han "around ten" during the bottle chapters and does
	# not restate his exact age until the four-year jump. Normalize older saves
	# that carried CH0001's exact age forward through this timepoint.
	if has_flag("frm_bottle_sealed_examined") and not has_flag("frm_four_years_later"):
		protagonist_age_min = 10
		protagonist_age_max = 13
	if has_flag("frm_four_years_later"):
		protagonist_age_min = maxi(protagonist_age_min, 14)
		protagonist_age_max = maxi(protagonist_age_max, 14)
	if has_flag("frm_mo_transfer_failed") and not has_flag("frm_mo_dead"):
		flags["frm_mo_transfer_failed"] = false
	if has_flag("frm_quhun_named") and not has_flag("frm_iron_slave_bound"):
		flags["frm_quhun_named"] = false
	if has_flag("frm_li_chang_treatment_completed") and not has_flag("frm_elder_treatment_started"):
		flags["frm_li_chang_treatment_completed"] = false
	if has_flag("frm_wind_art_training_completed") and not has_flag("frm_li_chang_treatment_completed"):
		flags["frm_wind_art_training_completed"] = false
	for technique_flag in ["frm_wind_art_unlocked", "frm_fireball_unlocked", "frm_luo_yan_step_unlocked"]:
		if has_flag(technique_flag) and not has_flag("frm_wind_art_training_completed"):
			flags[technique_flag] = false
	# Pre-receipt saves from early U4 builds could contain the local training
	# trigger's speculative age/layer write. The Host completion flag is now the
	# durable progression gate, so normalize those saves to the prior source
	# checkpoint instead of preserving uncommitted growth.
	if not has_flag("frm_wind_art_training_completed"):
		protagonist_age_min = mini(protagonist_age_min, 17)
		protagonist_age_max = mini(protagonist_age_max, 17)
		changchun_gong_layer = mini(changchun_gong_layer, 6)
	if has_flag("frm_caixia_infiltration_started") and not _u4_techniques_are_ready():
		flags["frm_caixia_infiltration_started"] = false
	if has_flag("frm_caixia_raid_completed") and not has_flag("frm_caixia_infiltration_started"):
		flags["frm_caixia_raid_completed"] = false
	if has_flag("frm_return_home_completed") and not has_flag("frm_caixia_raid_completed"):
		flags["frm_return_home_completed"] = false

func _u4_techniques_are_ready() -> bool:
	return has_flag("frm_wind_art_training_completed") \
		and has_flag("frm_wind_art_used") \
		and has_flag("frm_luo_yan_step_used") \
		and has_flag("frm_fireball_close_contact_used")

static func _saved_int(data: Dictionary, key: String, fallback: int) -> int:
	var value: Variant = data.get(key, fallback)
	return value if value is int else fallback
