class_name FRMPracticeProfile
extends Resource
## Finite local interaction parameters; no rewards or arbitrary script calls.
@export_range(1, 12) var breath_count := 3
@export var beat_center := 0.62
@export var beat_tolerance := 0.22
@export var beat_timeout := 1.15
@export var event_prerequisites: Dictionary[String, String] = {
	"frm_event_formula_assessment": "frm_event_qixuan_admission_trial",
	"frm_event_first_layer_recovery": "frm_event_formula_assessment"
}
@export var prerequisite_flags: Dictionary[String, String] = {
	"frm_event_qixuan_admission_trial": "frm.story.qixuan_named_disciple.placed",
	"frm_event_formula_assessment": "frm.story.formula_assessment.completed"
}

func validation_error() -> String:
	if breath_count < 1 or breath_count > 12 or not is_finite(beat_center) or not is_finite(beat_tolerance) or not is_finite(beat_timeout) or beat_center <= 0 or beat_tolerance <= 0 or beat_timeout <= beat_center + beat_tolerance:
		return "practice_timing_invalid"
	for event: String in event_prerequisites:
		var prerequisite: String = event_prerequisites[event]
		if NPSApprovedEventCatalog.get_definition(event).is_empty() or NPSApprovedEventCatalog.get_definition(prerequisite).is_empty() or not prerequisite_flags.has(prerequisite):
			return "practice_host_binding_invalid"
	return ""
