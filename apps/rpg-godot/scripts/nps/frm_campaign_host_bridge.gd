extends Node
## Connects the authored FRM world to the existing NPS catalog and reusable player UI.

const PLAYER_UI_SCENE := "res://scenes/ui/player_rpg_ui.tscn"
const PRESENTATION_ROUTE_REGISTRY_PATH := "res://resources/performances/presentation-routes.tres"

var _presentation_route_registry: NPSPresentationRouteRegistry

func _route_registry() -> NPSPresentationRouteRegistry:
	if _presentation_route_registry == null:
		_presentation_route_registry = load(PRESENTATION_ROUTE_REGISTRY_PATH) as NPSPresentationRouteRegistry
	return _presentation_route_registry

func _resolve_event_route(event_id: String) -> Dictionary:
	var routes := _route_registry()
	if routes == null:
		return {"ok": false, "error": "route_registry_unavailable", "event_id": event_id}
	return routes.resolve(event_id, str(world.scene_file_path) if world != null else "")

func _performance_definition(event_id: String, approved_scenes: Array[PackedScene]) -> NPSPerformanceDefinition:
	var routes := _route_registry()
	if routes == null:
		return null
	var route := routes.get_route(event_id)
	if route == null:
		return null
	var world_scene_path := str(world.scene_file_path) if world != null else ""
	# Compatibility for existing callers that supply the already-resolved scene:
	# derive the matching world route from data instead of encoding an event branch.
	if approved_scenes.size() == 1:
		for variant in route.world_scene_variants:
			if variant != null and approved_scenes[0].resource_path == variant.scene_path:
				world_scene_path = variant.world_scene_path
				break
	return _performance_definition_from_resolution(routes.resolve(event_id, world_scene_path))

func _performance_definition_from_resolution(resolution: Dictionary) -> NPSPerformanceDefinition:
	if not bool(resolution.get("ok", false)) or not bool(resolution.get("has_edition_pair", false)):
		return null
	var key := "replacement" if OS.is_debug_build() and OS.get_environment("GV001_EDITION") == "replacement" else "technical"
	var definition := resolution.get(key) as NPSPerformanceDefinition
	if definition == null:
		return null
	# The selected authored Resource owns its scenes. Replacing a local edition
	# must not be silently overwritten by the route's legacy fallback scene.
	return definition.duplicate(true)

func _on_presentation_return(marker_id: String) -> void:
	if world == null or not is_instance_valid(world):
		return
	var marker := world.get_node_or_null("Transfers/" + marker_id) as Node2D
	var player: PlayerEntity = Globals.get_player(1)
	if marker != null and player != null:
		player.stop()
		player.global_position = marker.global_position
	elif world.has_method("_show_message"):
		world.call("_show_message", "演出返回点暂不可用，已保留当前合法位置。")

func _on_presentation_failed(_event_id: String, _reason: String) -> void:
	if world != null and world.has_method("_show_message"):
		world.call("_show_message", "这一段暂时无法播放，已保留进度，可以稍后重试。")

func _on_presentation_pending(_event_id: String, reason: String) -> void:
	if reason == "checkpoint_persist_failed" and world != null and world.has_method("_show_message"):
		world.call("_show_message", "演出检查点暂未保存，请在可保存时重试存档。")

var world: Node
var conductor: NPSConductor
var player_ui: CanvasLayer
var agent_adapter: FRMScopedAgentAdapter
var agent_provider: FRMDeterministicFakeProvider
var local_transport: Node
var _local_config_requested := false
var _active_agent_request := ""
var _active_agent_context: Dictionary = {}

func _init() -> void:
	# The character panel pauses the world, but deadlines and cancellation must run.
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	call_deferred("_bind_campaign")

func _bind_campaign() -> void:
	world = get_parent()
	if world == null or not world.has_signal("story_beat_requested"):
		queue_free()
		return
	conductor = world.get_node_or_null("NPSConductor") as NPSConductor
	if conductor == null:
		push_error("FRM world has no existing NPSConductor")
		return
	world.connect("story_beat_requested", _on_story_beat_requested)
	if world.has_signal("campaign_world_initialized"):
		world.connect("campaign_world_initialized", _on_campaign_world_initialized)
	conductor.ended.connect(_on_story_beat_ended)
	conductor.started.connect(_on_story_beat_started)
	conductor.return_requested.connect(_on_presentation_return)
	conductor.presentation_failed.connect(_on_presentation_failed)
	conductor.presentation_pending.connect(_on_presentation_pending)
	var ui_scene := load(PLAYER_UI_SCENE) as PackedScene
	if ui_scene == null:
		push_error("FRM player UI scene is missing")
		return
	player_ui = ui_scene.instantiate() as CanvasLayer
	player_ui.name = "FRMPlayerRpgUi"
	player_ui.layer = 36
	world.add_child(player_ui)
	if player_ui.has_signal("story_replay_requested"):
		player_ui.connect("story_replay_requested", _on_story_replay_requested)
	if player_ui.has_signal("agent_opt_in_changed"):
		player_ui.connect("agent_opt_in_changed", _on_agent_opt_in_changed)
	if player_ui.has_signal("agent_request_submitted"):
		player_ui.connect("agent_request_submitted", _on_agent_request_submitted)
	agent_adapter = FRMScopedAgentAdapter.new(false)
	agent_provider = FRMDeterministicFakeProvider.new()
	_configure_local_transport()
	if world.has_signal("interaction_changed"):
		world.connect("interaction_changed", _on_interaction_changed)
	if world.has_signal("objective_changed"):
		world.connect("objective_changed", _on_objective_changed)
	_sync_ui_context()
	_sync_agent_context()
	if bool(world.get("_campaign_world_initialized")):
		call_deferred("_resume_pending_story_event")

func _event_scenes(event_id: String) -> Array[PackedScene]:
	var result: Array[PackedScene] = []
	var resolution := _resolve_event_route(event_id)
	if not bool(resolution.get("ok", false)):
		return result
	var scene := resolution.get("scene") as PackedScene
	if scene != null:
		result.append(scene)
	return result

func _event_map_matches(event_id: String, map_id: String) -> bool:
	var routes := _route_registry()
	if routes == null:
		return false
	var route := routes.get_route(event_id)
	return route != null and route.map_id == map_id

func _on_story_beat_requested(event_id: String, map_id: String) -> void:
	var routes := _route_registry()
	if routes == null:
		push_warning("FRM story event rejected because the presentation route registry is unavailable: %s" % event_id)
		return
	if not routes.contains_event_id(event_id):
		push_warning("FRM story event rejected because no presentation route is registered: %s" % event_id)
		return
	if routes.get_route(event_id) == null:
		push_warning("FRM story event rejected because its presentation route is invalid or duplicated: %s" % event_id)
		return
	if not _event_map_matches(event_id, map_id):
		push_warning("FRM story event rejected outside its authored map: %s @ %s" % [event_id, map_id])
		return
	_start_story_event(event_id)

func _start_story_event(event_id: String) -> void:
	# Opening outcomes remain ordered by existing Host receipts, never by a
	# presentation's local cursor, a training score or an Agent response.
	if not _opening_story_prerequisite_verified(event_id):
		if world != null and world.has_method("_show_message"):
			world.call("_show_message", "请先完成前一段经历，再继续这段故事。")
		return
	var route_resolution := _resolve_event_route(event_id)
	if not bool(route_resolution.get("ok", false)):
		if world != null and world.has_method("_show_message"):
			world.call("_show_message", "演出资源暂不可用，进度已保留，请检查当前路线内容。")
		return
	var route_map_id := str(route_resolution.get("map_id", ""))
	if world == null or str(world.get("map_id")) != route_map_id:
		push_warning("FRM story event rejected outside its registered map: %s @ %s" % [event_id, str(world.get("map_id")) if world != null else ""])
		return
	var approved_scenes: Array[PackedScene] = []
	var resolved_scene := route_resolution.get("scene") as PackedScene
	if resolved_scene != null:
		approved_scenes.append(resolved_scene)
	if approved_scenes.is_empty() or conductor == null or conductor.active:
		return
	var activation_id := event_id
	var current_campaign: Variant = world.get("campaign")
	var training_prerequisite_verified := false
	if event_id == "frm_event_wind_art_training":
		training_prerequisite_verified = world.has_method("_host_story_event_committed") \
			and bool(world.call("_host_story_event_committed", "frm_event_li_chang_treatment", "frm.story.li_chang_treatment.completed"))
		if not training_prerequisite_verified:
			if world.has_method("_show_message"):
				world.call("_show_message", "Host 尚未确认李长老救治；训练演出不会启动。")
			return
	var stage_context := {
		"map_id": route_map_id,
		"changchun_gong_layer": int(current_campaign.get("changchun_gong_layer")) if current_campaign != null else 0,
		"protagonist_age_min": int(current_campaign.get("protagonist_age_min")) if current_campaign != null else 0,
		"protagonist_age_max": int(current_campaign.get("protagonist_age_max")) if current_campaign != null else 0,
		"training_prerequisite_verified": training_prerequisite_verified
	}
	conductor.set_presentation_context(stage_context)
	var owner: SaveFileManager = DataManager.get_file_data()
	var existing_value: Variant = owner.nps_activations.get(activation_id, {}) if owner != null else {}
	if not existing_value is Dictionary:
		if world.has_method("_show_message"):
			world.call("_show_message", "存档中的剧情记录暂不可恢复，原档已保留。")
		return
	var existing: Dictionary = existing_value
	var definition := _performance_definition_from_resolution(route_resolution)
	if bool(route_resolution.get("has_edition_pair", false)) and definition == null:
		if world.has_method("_show_message"):
			world.call("_show_message", "演出资源与当前事件不匹配，请检查内容版本。进度已保留。")
		return
	var started := false
	if existing.get("status", "") == "committed":
		started = conductor.replay_bound_catalog_presentation(definition, activation_id) if definition != null \
			else conductor.replay_host_presentation(activation_id, approved_scenes)
	else:
		started = conductor.begin_bound_catalog_presentation(definition) if definition != null \
			else conductor.begin_catalog_presentation(activation_id, event_id, approved_scenes)
	if not started and world.has_method("_show_message"):
		world.call("_show_message", "剧情暂时无法打开；当前路线和存档保持可恢复。")

func _opening_story_prerequisite_verified(event_id: String) -> bool:
	var prior_event := ""
	var prior_flag := ""
	if event_id == "frm_event_formula_assessment":
		prior_event = "frm_event_qixuan_admission_trial"
		prior_flag = "frm.story.qixuan_named_disciple.placed"
	elif event_id == "frm_event_first_layer_recovery":
		prior_event = "frm_event_formula_assessment"
		prior_flag = "frm.story.formula_assessment.completed"
	else:
		return true
	return world != null and world.has_method("_host_story_event_committed") \
		and bool(world.call("_host_story_event_committed", prior_event, prior_flag))

func _on_campaign_world_initialized() -> void:
	call_deferred("_resume_pending_story_event")

## A save taken during an NPS presentation retains a pending Host activation,
## while its presentation stage is intentionally transient. Reopen the authored
## presentation from stage one after Continue; Host settlement remains one-shot.
func _resume_pending_story_event() -> void:
	if world == null or conductor == null or conductor.active:
		return
	if SceneManager._loading_in_progress:
		await SceneManager.load_complete
	if not is_inside_tree() or world == null or conductor == null or conductor.active:
		return
	var owner: SaveFileManager = DataManager.get_file_data()
	if owner == null:
		return
	var map_id := str(world.get("map_id"))
	var routes := _route_registry()
	if routes == null:
		return
	for route_value in routes.routes:
		var route := route_value as NPSPresentationRoute
		if route == null or route.map_id != map_id:
			continue
		var event_id := route.event_id
		var saved: Variant = owner.nps_activations.get(event_id, {})
		if not saved is Dictionary or not NPSApprovedEventCatalog.activation_shape_error(saved).is_empty():
			if world.has_method("_show_message"):
				world.call("_show_message", "剧情记录格式异常；原存档已保留，请恢复有效存档。")
			return
		var activation: Dictionary = saved
		if str(activation.get("status", "")) == "pending":
			_on_story_beat_requested(event_id, map_id)
			return

func _on_story_replay_requested(event_id: String) -> void:
	if player_ui != null and player_ui.has_method("close_page"):
		player_ui.call("close_page")
	var routes := _route_registry()
	if routes == null or not routes.contains_event_id(event_id):
		push_warning("FRM story replay rejected because no presentation route is registered: %s" % event_id)
		return
	if routes.get_route(event_id) == null:
		push_warning("FRM story replay rejected because its presentation route is invalid or duplicated: %s" % event_id)
		return
	_start_story_event(event_id)

func _on_story_beat_started(_event_id: String) -> void:
	# The tree pause freezes velocity too. Discard residual walking momentum at
	# the real handover so a released key cannot slide the player after return.
	var entities := world.get_node_or_null("Entities") if is_instance_valid(world) else null
	if entities == null: return
	for entity in entities.get_children():
		if entity is PlayerEntity: entity.stop()

func _on_story_beat_ended(_event_id: String, _outcome: String) -> void:
	if world != null and world.has_method("_on_story_event_ended"):
		world.call_deferred("_on_story_event_ended", _event_id, _outcome)
	if world != null and world.has_method("_refresh_hud"):
		world.call_deferred("_refresh_hud")
	if player_ui != null and player_ui.has_method("refresh"):
		player_ui.call_deferred("refresh")

func _on_interaction_changed(copy: String, action_copy: String) -> void:
	if player_ui != null and player_ui.has_method("set_interaction_prompt"):
		var fallback_action := "E 互动"
		if world != null and world.has_method("get_interaction_action_copy"):
			fallback_action = str(world.call("get_interaction_action_copy"))
		player_ui.call("set_interaction_prompt", copy, action_copy if not action_copy.is_empty() else fallback_action)
	_sync_agent_context()

func _on_objective_changed(copy: String) -> void:
	if player_ui != null and player_ui.has_method("set_objective_hint"):
		player_ui.call("set_objective_hint", copy)

func _sync_ui_context() -> void:
	if player_ui == null or world == null or not world.has_method("get_frm_ui_context"):
		return
	var context: Dictionary = world.call("get_frm_ui_context")
	_on_interaction_changed(str(context.get("prompt", "")), str(context.get("action", "")))
	_on_objective_changed(str(context.get("objective", "")))

func _sync_agent_context() -> void:
	if player_ui == null or world == null or not player_ui.has_method("set_agent_context_available"):
		return
	var context: Dictionary = world.call("get_mo_agent_context") if world.has_method("get_mo_agent_context") else {}
	var available := not context.is_empty()
	if not available and agent_adapter != null:
		_cancel_local_request()
		agent_adapter.set_player_opt_in(false)
	player_ui.call("set_agent_context_available", available, int(context.get("source_chapter_number", 0)))

func _on_agent_opt_in_changed(enabled: bool) -> void:
	if agent_adapter == null:
		return
	var current_context: Dictionary = world.call("get_mo_agent_context") if world != null and world.has_method("get_mo_agent_context") else {}
	if not enabled or current_context.is_empty():
		_cancel_local_request()
	agent_adapter.set_player_opt_in(enabled and not current_context.is_empty())
	if enabled and current_context.is_empty() and player_ui != null:
		player_ui.call("set_agent_context_available", false, 0)

func _on_agent_request_submitted(player_text: String) -> void:
	if agent_adapter == null or agent_provider == null or player_ui == null:
		return
	# Re-resolve actor and beat from the live Host after submission. The UI sends
	# only player-authored text and cannot widen the adapter observation.
	var context: Dictionary = world.call("get_mo_agent_context") if world != null and world.has_method("get_mo_agent_context") else {}
	if context.is_empty():
		agent_adapter.set_player_opt_in(false)
		player_ui.call("set_agent_context_available", false, 0)
		player_ui.call("set_agent_response", FRMScopedAgentAdapter.OFFLINE_FALLBACK_TEXT, "墨大夫不在当前交谈范围；本地请求已取消。")
		return
	if _local_config_requested:
		_submit_local_request(context, player_text)
		return
	var response := agent_adapter.respond_with_local_fake(context, player_text, agent_provider, Time.get_ticks_msec())
	var status_copy := "本地离线模拟回答 · 无进度、存档或奖励写入"
	if response.status == "provider_rejected":
		status_copy = "本地模拟输出未通过章节/身份校验；显示安全回退文本。"
	elif response.proposal != null:
		var host_accepted := bool(world.call("validate_mo_agent_presentation_proposal", response.proposal))
		status_copy = "Host 仅验证了演示请求；未应用任何玩法效果。" if host_accepted else "Host 未接受演示请求；未应用任何玩法效果。"
	player_ui.call("set_agent_response", response.text, status_copy)

func _exit_tree() -> void:
	_cancel_local_request()
	if agent_adapter != null:
		agent_adapter.set_player_opt_in(false)

func _configure_local_transport() -> void:
	var endpoint := OS.get_environment("FRM_LOCAL_AGENT_ENDPOINT").strip_edges()
	var model := OS.get_environment("FRM_LOCAL_AGENT_MODEL").strip_edges()
	_local_config_requested = not endpoint.is_empty() or not model.is_empty()
	if not _local_config_requested:
		return
	player_ui.call("set_agent_provider_mode", true, false)
	if endpoint.is_empty() or model.is_empty():
		return
	var provider_script = load("res://scripts/agents/frm_loopback_agent_provider.gd")
	if provider_script == null:
		return
	local_transport = provider_script.new()
	add_child(local_transport)
	if local_transport.configure(endpoint, model) != OK:
		local_transport.queue_free()
		local_transport = null
		return
	local_transport.completed.connect(_on_local_completed)
	player_ui.call("set_agent_provider_mode", true, true)

func _submit_local_request(context: Dictionary, player_text: String) -> void:
	if not _active_agent_request.is_empty():
		return
	if local_transport == null:
		player_ui.call("set_agent_response", FRMScopedAgentAdapter.OFFLINE_FALLBACK_TEXT, "本机端点未正确配置；已离线回退。")
		return
	var started := agent_adapter.begin_request(context, player_text, Time.get_ticks_msec())
	if started.get("response") != null:
		player_ui.call("set_agent_response", started.response.text, "请求未满足当前交谈条件；已离线回退。")
		return
	var request: Dictionary = started.request
	_active_agent_request = str(request.request_id)
	_active_agent_context = context.duplicate(true)
	player_ui.call("set_agent_pending", true)
	if local_transport.submit(request) != OK:
		_cancel_local_request()
		player_ui.call("set_agent_response", FRMScopedAgentAdapter.OFFLINE_FALLBACK_TEXT, "本机服务暂不可用；已离线回退。")

func _cancel_local_request() -> void:
	# Invalidate first: a transport may emit its terminal callback synchronously on cancel.
	var cancelled_id := _active_agent_request
	_active_agent_request = ""
	_active_agent_context.clear()
	if agent_adapter != null and not cancelled_id.is_empty():
		agent_adapter.cancel_request(cancelled_id)
	if is_instance_valid(local_transport):
		local_transport.cancel()
	if is_instance_valid(player_ui):
		player_ui.call("set_agent_pending", false)

func _process(_delta: float) -> void:
	if _active_agent_request.is_empty() or agent_adapter == null:
		return
	var context: Dictionary = world.call("get_mo_agent_context") if is_instance_valid(world) and world.has_method("get_mo_agent_context") else {}
	if context != _active_agent_context:
		_cancel_local_request()
		return
	var expired := agent_adapter.expire_due_requests(Time.get_ticks_msec())
	if expired.has(_active_agent_request):
		_cancel_local_request()
		player_ui.call("set_agent_response", FRMScopedAgentAdapter.OFFLINE_FALLBACK_TEXT, "本机回答超时；已离线回退，可继续游戏。")

func _on_local_completed(request_id: String, output: Dictionary, error: String) -> void:
	if request_id != _active_agent_request or request_id.is_empty():
		return
	var context: Dictionary = world.call("get_mo_agent_context") if is_instance_valid(world) and world.has_method("get_mo_agent_context") else {}
	if context != _active_agent_context or not agent_adapter.player_opted_in:
		_cancel_local_request()
		return
	var response := agent_adapter.receive_provider_result(request_id, output if error.is_empty() else {}, Time.get_ticks_msec())
	# Visible citations alone cannot validate generated prose. Until a grounded
	# dialogue contract exists, render only Host-authored facts selected by valid IDs.
	if response.status == "completed":
		var grounded := _local_grounded_text(context, response.source_claim_ids)
		if grounded.is_empty():
			response.status = "provider_rejected"
			response.text = FRMScopedAgentAdapter.OFFLINE_FALLBACK_TEXT
			response.proposal = null
		else:
			response.text = grounded
	_active_agent_request = ""
	_active_agent_context.clear()
	player_ui.call("set_agent_pending", false)
	var status := "本机服务选取当前已知资料；自由文本未采用，模型来源未验证。"
	if response.status != "completed":
		status = "本机回答不可用或未通过校验；已离线回退。"
	elif response.proposal != null:
		var accepted := bool(world.call("validate_mo_agent_presentation_proposal", response.proposal))
		status = "Host已验证演示建议；未应用玩法效果。" if accepted else "Host拒绝演示建议；未应用玩法效果。"
	player_ui.call("set_agent_response", response.text, status)

func _local_grounded_text(context: Dictionary, claim_ids: Array[String]) -> String:
	var projected := FRMMoDafuObservation.project(context)
	if not bool(projected.get("ok", false)):
		return ""
	var lines: PackedStringArray = []
	var length := 0
	for fact: Dictionary in projected.observation.visible_facts:
		if str(fact.claim_id) not in claim_ids:
			continue
		var summary := str(fact.summary)
		if length + summary.length() + 1 > FRMScopedAgentAdapter.MAX_OUTPUT_CHARACTERS:
			continue
		lines.append(summary)
		length += summary.length() + 1
	return "\n".join(lines)
