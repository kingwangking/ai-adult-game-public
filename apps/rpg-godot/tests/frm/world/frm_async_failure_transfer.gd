extends Transfer
## Test double that accepts a route request and reports a later scene-load failure.

var staged_campaign_data: Dictionary = {}
var failure_emitted := false
var unrelated_host_update_flag := "frm_li_girl_observed"

func transfer(_params: Dictionary) -> void:
	Globals.transfer_start.emit()
	DataManager.save_level_data()
	var current_level := Globals.get_current_level() as FRMWorldLevel
	if current_level != null and is_instance_valid(current_level.campaign):
		staged_campaign_data = DataManager.get_node_data(String(current_level.campaign.get_path())).duplicate(true)
	SceneManager._loading_in_progress = true
	call_deferred("_emit_async_failure")

func _emit_async_failure() -> void:
	var current_level := Globals.get_current_level() as FRMWorldLevel
	if current_level != null and is_instance_valid(current_level.campaign) and not unrelated_host_update_flag.is_empty():
		current_level.campaign.set_flag(unrelated_host_update_flag)
	DataManager.save_level_data()
	transfer_failed.emit(level_path)
	Globals.transfer_complete.emit()
	SceneManager._loading_in_progress = false
	failure_emitted = true
