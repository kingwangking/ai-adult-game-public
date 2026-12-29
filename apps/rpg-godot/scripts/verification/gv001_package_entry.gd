extends RefCounted
## Bounded Debug-package verification entry; official templates disable CLI scene overrides.
## This table is local test tooling, never a content/Host routing API.

const CASE_SCENES := {
	"type-art-bindings": "res://tests/nps/type_art_bindings_runner.tscn",
	"type-world-assembly": "res://tests/nps/type_world_assembly_runner.tscn",
	"type-play01-video": "res://tests/prototypes/play01_video_runner.tscn",
	"type-play01-normal": "res://tests/prototypes/play01_runner.tscn",
	"type-play01-skip": "res://tests/prototypes/play01_runner.tscn",
	"type-play01-reader": "res://tests/prototypes/play01_runner.tscn",
	"type-practice-host": "res://tests/frm/type_practice_host_runner.tscn",
	"type-map-composition": "res://tests/frm/type_map_composition_runner.tscn",
	"type-gameplay-composition": "res://tests/frm/type_gameplay_composition_runner.tscn",
	"type-stage-composition": "res://tests/nps/type_stage_composition_runner.tscn",
	"type-text-bindings": "res://tests/nps/type_text_bindings_runner.tscn",
	"type-production-writer": "res://tests/frm/type_production_journey_runner.tscn",
	"type-production-reader": "res://tests/frm/type_production_journey_runner.tscn",
	"opening-home": "res://tests/prototypes/frm_opening_home_runner.tscn",
	"opening-town": "res://tests/prototypes/frm_opening_town_runner.tscn",
	"opening-climb": "res://tests/frm/world/frm_qixuan_climb_trial_runner.tscn",
	"opening-training": "res://tests/frm/world/frm_opening_training_level_runner.tscn",
	"opening-ch6-9": "res://tests/nps/frm_opening_ch6_9_stage_runner.tscn",
	"opening-outcomes": "res://tests/nps/frm_opening_outcomes_runner.tscn",
	"performance-binding": "res://tests/nps/performance_binding_runner.tscn",
	"opening-performance-audio-caption": "res://tests/nps/frm_performance_runner.tscn",
	"presentation-recovery-writer": "res://tests/nps/presentation_recovery_process_runner.tscn",
	"presentation-recovery-reader": "res://tests/nps/presentation_recovery_process_runner.tscn",
	"video-stage": "res://tests/nps/video_stage_runner.tscn",
	"presentation-preferences": "res://tests/nps/presentation_preferences_runner.tscn",
	"settings-reduced-motion": "res://tests/ui/reduced_motion_settings_runner.tscn",
	"opening-bottle": "res://tests/frm/world/frm_opening_training_level_runner.tscn",
	"opening-bottle-process-writer": "res://tests/frm/world/frm_opening_training_level_runner.tscn",
	"opening-bottle-process-reader": "res://tests/frm/world/frm_opening_training_level_runner.tscn",
	"opening-family-consumer": "res://tests/nps/opening_departure_preview_runner.tscn",
	"bound-performance-soak-20": "res://tests/nps/frm_w4_soak_runner.tscn",
	"package-save-writer": "res://tests/ui/normal_save_process_runner.tscn",
	"package-save-reader": "res://tests/ui/normal_save_process_runner.tscn",
}

static func resolve_request(arguments: PackedStringArray, debug_build: bool) -> Dictionary:
	var requests: Array[String] = []
	for argument: String in arguments:
		if argument.begins_with("gv001_case="):
			requests.append(argument.trim_prefix("gv001_case="))
	if requests.is_empty():
		return {"requested": false}
	if not debug_build:
		return {"requested": true, "error": "debug_build_required"}
	if requests.size() != 1:
		return {"requested": true, "error": "exactly_one_case_required"}
	var case_id := requests[0]
	if not CASE_SCENES.has(case_id):
		return {"requested": true, "error": "case_not_allowed"}
	return {"requested": true, "case_id": case_id, "scene_path": CASE_SCENES[case_id]}
