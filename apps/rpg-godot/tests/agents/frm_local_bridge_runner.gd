extends Node
## Regression for the optional loopback bridge lifecycle using a synthetic Host
## and fake transport. This runner never opens a socket or calls a model.

const Adapter = preload("res://scripts/agents/frm_scoped_agent_adapter.gd")
const Observation = preload("res://scripts/agents/frm_mo_dafu_observation.gd")
const FakeProvider = preload("res://scripts/agents/frm_deterministic_fake_provider.gd")
const PlayerUiScene = preload("res://scenes/ui/player_rpg_ui.tscn")


class SyntheticHost extends Node:
	var host_context: Dictionary = {}
	var host_validation_calls := 0

	func get_mo_agent_context() -> Dictionary:
		return host_context.duplicate(true)

	func validate_mo_agent_presentation_proposal(_proposal: Variant) -> bool:
		host_validation_calls += 1
		return false


class FakeTransport extends Node:
	signal completed(request_id: String, output: Dictionary, error: String)

	var submit_count := 0
	var cancel_count := 0
	var last_request: Dictionary = {}

	func submit(request: Dictionary) -> int:
		submit_count += 1
		last_request = request.duplicate(true)
		return OK

	func cancel() -> void:
		cancel_count += 1

	func complete(request_id: String, output: Dictionary, error: String = "") -> void:
		completed.emit(request_id, output, error)


class HarnessBridge extends "res://scripts/nps/frm_campaign_host_bridge.gd":
	func _ready() -> void:
		# The runner wires a synthetic Host and UI explicitly; skip production binding.
		pass


var passed := 0
var failures: Array[String] = []
var _host: SyntheticHost
var _ui: CanvasLayer
var _bridge: Node
var _transport: FakeTransport


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_LOCAL_BRIDGE_PASS ", label)
	else:
		failures.append(label)
		push_error("FRM_LOCAL_BRIDGE_FAIL " + label)


func _run() -> void:
	_host = SyntheticHost.new()
	_host.name = "SyntheticMoHost"
	_host.host_context = Observation.host_context_for_chapter(5)
	add_child(_host)
	_ui = PlayerUiScene.instantiate() as CanvasLayer
	add_child(_ui)
	await get_tree().process_frame

	_bridge = HarnessBridge.new()
	_bridge.set("world", _host)
	_bridge.set("player_ui", _ui)
	_bridge.set("agent_adapter", Adapter.new(false))
	_bridge.set("agent_provider", FakeProvider.new())
	_bridge.set("_local_config_requested", true)
	add_child(_bridge)
	_transport = FakeTransport.new()
	_bridge.set("local_transport", _transport)
	_transport.completed.connect(Callable(_bridge, "_on_local_completed"))
	_ui.agent_opt_in_changed.connect(Callable(_bridge, "_on_agent_opt_in_changed"))
	_ui.agent_request_submitted.connect(Callable(_bridge, "_on_agent_request_submitted"))

	_ui.call("set_agent_context_available", true, 5)
	_ui.call("_on_agent_opt_in_toggled", true)
	_check("explicit opt-in enables the Host-scoped CH0005 request and bridge runs while paused",
		_bridge.get("agent_adapter").player_opted_in
		and _bridge.process_mode == Node.PROCESS_MODE_ALWAYS
		and process_mode == Node.PROCESS_MODE_ALWAYS)

	_set_question("莫大夫，我今天该做些什么？")
	_ui.call("_submit_agent_request")
	var first_request_id := str(_transport.last_request.get("request_id", ""))
	var agent_input := _ui.get("_agent_input") as LineEdit
	var submit_button := _ui.get("_agent_submit_button") as Button
	_check("submission sends exactly one request and shows pending UI",
		_transport.submit_count == 1 and not first_request_id.is_empty()
		and bool(_ui.get("_agent_pending"))
		and agent_input != null and not agent_input.editable
		and submit_button != null and submit_button.disabled)
	_set_question("duplicate request")
	_ui.call("_submit_agent_request")
	_bridge.call("_on_agent_request_submitted", "duplicate bridge request")
	_check("pending UI and bridge both enforce one in-flight request", _transport.submit_count == 1)

	var generated_prose := "我昨夜梦见你家屋后有一座金殿。"
	var valid_output := {
		"kind": "dialogue",
		"text": generated_prose,
		"claim_ids": ["mo_is_respected_gate_physician"],
		"proposal": {}
	}
	_transport.complete(first_request_id, valid_output)
	var response_label := _ui.get("_agent_response") as Label
	var status_label := _ui.get("_agent_status") as Label
	var expected_host_summary := str(Observation.CLAIMS["mo_is_respected_gate_physician"]["summary"])
	_check("valid transport result passes through the existing adapter to the UI",
		not bool(_ui.get("_agent_pending")) and response_label != null
		and response_label.text == expected_host_summary
		and not response_label.text.contains(generated_prose) and status_label != null
		and status_label.text.contains("模型来源未验证"))
	_check("dialogue response does not invoke Host proposal validation", _host.host_validation_calls == 0)

	_set_question("没有事实引用的问题")
	_ui.call("_submit_agent_request")
	var empty_claim_id := str(_transport.last_request.get("request_id", ""))
	var ungrounded_output := {
		"kind": "dialogue",
		"text": "我能预言你尚未经历的一切。",
		"claim_ids": [],
		"proposal": {}
	}
	_transport.complete(empty_claim_id, ungrounded_output)
	_check("valid shape with invented prose but no visible citations falls back",
		not bool(_ui.get("_agent_pending")) and response_label != null
		and response_label.text == Adapter.OFFLINE_FALLBACK_TEXT
		and not response_label.text.contains(ungrounded_output.text))
	_check("ungrounded result does not mutate Host", _host.host_validation_calls == 0)

	_set_question("请再说一次")
	_ui.call("_submit_agent_request")
	var malformed_id := str(_transport.last_request.get("request_id", ""))
	_transport.complete(malformed_id, {"kind": "dialogue", "text": "缺少契约字段"})
	_check("malformed result clears pending UI and displays adapter fallback",
		not bool(_ui.get("_agent_pending")) and response_label != null
		and response_label.text == Adapter.OFFLINE_FALLBACK_TEXT)
	_check("malformed result does not mutate Host", _host.host_validation_calls == 0)

	_set_question("等待超时测试")
	_ui.call("_submit_agent_request")
	var timeout_id := str(_transport.last_request.get("request_id", ""))
	var timeout_deadline := int(_transport.last_request.get("deadline_msec", 0))
	var timeout_cancel_count := _transport.cancel_count
	var agent_page_opened := bool(_ui.call("open_page", "agent"))
	_check("agent page opens and pauses the game before its request deadline",
		agent_page_opened and get_tree().paused and str(_ui.get("_current_page")) == "agent")
	var timeout_reached := await _wait_until_wall_clock(timeout_deadline, 7000)
	if timeout_reached:
		# process_frame fires before Node._process; yield once more so the ALWAYS bridge runs.
		await get_tree().process_frame
		_check("deadline returns usable fallback, clears pending, and cancels transport",
			not bool(_ui.get("_agent_pending")) and response_label != null
			and response_label.text == Adapter.OFFLINE_FALLBACK_TEXT
			and _transport.cancel_count == timeout_cancel_count + 1
			and get_tree().paused and str(_ui.get("_current_page")) == "agent")
		var timeout_status_after_expiry := status_label.text if status_label != null else ""
		_transport.complete(timeout_id, valid_output)
		_check("late completion after timeout is ignored", status_label != null
			and status_label.text == timeout_status_after_expiry
			and response_label.text == Adapter.OFFLINE_FALLBACK_TEXT)
	else:
		_check("real request deadline is reached within the 7-second wall-clock bound", false)
		_ui.call("close_page")
		_ui.call("_on_agent_opt_in_toggled", false)
		_transport.complete(timeout_id, valid_output)
	if get_tree().paused:
		_ui.call("close_page")

	_set_question("退出同意测试")
	if not _bridge.get("agent_adapter").player_opted_in:
		_ui.call("_on_agent_opt_in_toggled", true)
	_ui.call("_submit_agent_request")
	var opt_out_id := str(_transport.last_request.get("request_id", ""))
	var opt_out_cancel_count := _transport.cancel_count
	_ui.call("_on_agent_opt_in_toggled", false)
	_check("opt-out cancels the active transport and disables the adapter",
		_transport.cancel_count == opt_out_cancel_count + 1
		and not _bridge.get("agent_adapter").player_opted_in
		and not bool(_ui.get("_agent_pending")))
	var status_after_opt_out := status_label.text if status_label != null else ""
	_check("opt-out removes the stale waiting status", not status_after_opt_out.contains("等待本机回答"))
	_transport.complete(opt_out_id, valid_output)
	_check("late completion after opt-out is ignored", status_label != null
		and status_label.text == status_after_opt_out and response_label.text == Adapter.OFFLINE_FALLBACK_TEXT)

	_ui.call("_on_agent_opt_in_toggled", true)
	_set_question("章节切换测试")
	_ui.call("_submit_agent_request")
	var chapter_change_id := str(_transport.last_request.get("request_id", ""))
	var chapter_change_cancel_count := _transport.cancel_count
	_host.host_context = Observation.host_context_for_chapter(6)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("Host chapter change cancels the old scoped request",
		_transport.cancel_count == chapter_change_cancel_count + 1
		and not bool(_ui.get("_agent_pending")))
	var status_after_chapter_change := status_label.text if status_label != null else ""
	_check("chapter change removes the stale waiting status", not status_after_chapter_change.contains("等待本机回答"))
	_transport.complete(chapter_change_id, valid_output)
	_check("late result from the previous chapter is rejected",
		status_label != null and status_label.text == status_after_chapter_change
		and response_label.text == Adapter.OFFLINE_FALLBACK_TEXT
		and _host.host_validation_calls == 0)
	_check("the bridge never dispatches to the deterministic fake provider",
		int(_bridge.get("agent_provider").get("call_count")) == 0)

	print("FRM_LOCAL_BRIDGE_RESULT passed=", passed, " failed=", failures.size(), " transport=fake_only model=not_called")
	_finish()


func _set_question(text: String) -> void:
	var agent_input := _ui.get("_agent_input") as LineEdit
	if agent_input != null:
		agent_input.text = text


func _wait_until_wall_clock(deadline_msec: int, max_wait_msec: int) -> bool:
	if deadline_msec <= 0:
		return false
	var wait_until := Time.get_ticks_msec() + max_wait_msec
	while Time.get_ticks_msec() < deadline_msec and Time.get_ticks_msec() < wait_until:
		await get_tree().process_frame
	return Time.get_ticks_msec() >= deadline_msec


func _finish() -> void:
	if is_instance_valid(_ui) and bool(_ui.get("_modal_open")):
		_ui.call("close_page")
	if get_tree().paused:
		get_tree().paused = false
	if is_instance_valid(_bridge):
		_bridge.call("_cancel_local_request")
		_bridge.get("agent_adapter").set_player_opt_in(false)
		_bridge.queue_free()
	if is_instance_valid(_host):
		_host.queue_free()
	if is_instance_valid(_ui):
		_ui.queue_free()
	if is_instance_valid(_transport):
		_transport.free()
	await get_tree().process_frame
	get_tree().quit(0 if failures.is_empty() else 2)
