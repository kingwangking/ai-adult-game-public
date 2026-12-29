extends Node
## Exercises the real HTTPRequest, campaign bridge, and PlayerRpgUi through a
## loopback-only fake OpenAI-compatible server. No model or external endpoint is used.

const Adapter = preload("res://scripts/agents/frm_scoped_agent_adapter.gd")
const Observation = preload("res://scripts/agents/frm_mo_dafu_observation.gd")
const FakeProvider = preload("res://scripts/agents/frm_deterministic_fake_provider.gd")
const PlayerUiScene = preload("res://scenes/ui/player_rpg_ui.tscn")


class LoopbackHttpFixture extends RefCounted:
	var server := TCPServer.new()
	var port := 0
	var accepted_count := 0
	var request_count := 0
	var request_line := ""
	var request_headers := ""
	var request_body := ""
	var clients: Array[Dictionary] = []
	var pending_peers: Array[StreamPeerTCP] = []

	func start() -> bool:
		for attempt in range(100):
			var candidate := 40000 + (randi() % 20000)
			if server.listen(candidate, "127.0.0.1") == OK:
				port = candidate
				return true
		return false

	func poll() -> void:
		while server.is_connection_available():
			clients.append({"peer": server.take_connection(), "buffer": PackedByteArray(), "handled": false})
			accepted_count += 1
		var index := clients.size() - 1
		while index >= 0:
			var client: Dictionary = clients[index]
			var peer := client["peer"] as StreamPeerTCP
			peer.poll()
			var peer_status := peer.get_status()
			if peer_status == StreamPeerTCP.STATUS_NONE or peer_status == StreamPeerTCP.STATUS_ERROR:
				clients.remove_at(index)
				index -= 1
				continue
			if peer_status != StreamPeerTCP.STATUS_CONNECTED:
				index -= 1
				continue
			var buffer: PackedByteArray = client["buffer"]
			var available := peer.get_available_bytes()
			if available < 0:
				clients.remove_at(index)
				index -= 1
				continue
			if available > 0:
				var received: Array = peer.get_data(available)
				if int(received[0]) == OK:
					var chunk: PackedByteArray = received[1]
					buffer.append_array(chunk)
					client["buffer"] = buffer
					clients[index] = client
			if not bool(client.get("handled", false)) and _request_is_complete(buffer):
				var separator := _header_end(buffer)
				request_headers = buffer.slice(0, separator).get_string_from_ascii()
				request_line = request_headers.split("\r\n")[0]
				request_body = buffer.slice(separator + 4, buffer.size()).get_string_from_utf8()
				request_count += 1
				client["handled"] = true
				clients[index] = client
				pending_peers.append(peer)
			if peer.get_status() == StreamPeerTCP.STATUS_NONE:
				clients.remove_at(index)
			index -= 1

	func reply_pending(body: String) -> Error:
		if pending_peers.is_empty():
			return ERR_DOES_NOT_EXIST
		var peer: StreamPeerTCP = pending_peers.pop_front()
		var payload := body.to_utf8_buffer()
		var response := "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % payload.size()
		var result: Error = peer.put_data(response.to_utf8_buffer() + payload)
		peer.disconnect_from_host()
		return result

	func _request_is_complete(buffer: PackedByteArray) -> bool:
		var separator := _header_end(buffer)
		if separator < 0:
			return false
		var header := buffer.slice(0, separator).get_string_from_ascii()
		var content_length := 0
		for line: String in header.split("\r\n"):
			if line.to_lower().begins_with("content-length:"):
				content_length = int(line.substr("content-length:".length()).strip_edges())
		return buffer.size() - separator - 4 >= content_length

	func _header_end(buffer: PackedByteArray) -> int:
		for offset in range(maxi(0, buffer.size() - 3)):
			if buffer[offset] == 13 and buffer[offset + 1] == 10 \
					and buffer[offset + 2] == 13 and buffer[offset + 3] == 10:
				return offset
		return -1

	func stop() -> void:
		for client: Dictionary in clients:
			(client["peer"] as StreamPeerTCP).disconnect_from_host()
		for peer: StreamPeerTCP in pending_peers:
			peer.disconnect_from_host()
		clients.clear()
		pending_peers.clear()
		server.stop()


class SyntheticHost extends Node:
	var host_context: Dictionary = {}
	var validation_calls := 0

	func get_mo_agent_context() -> Dictionary:
		return host_context.duplicate(true)

	func validate_mo_agent_presentation_proposal(_proposal: Variant) -> bool:
		validation_calls += 1
		return false


class HarnessBridge extends "res://scripts/nps/frm_campaign_host_bridge.gd":
	func _ready() -> void:
		# Bind the real bridge handlers explicitly to the synthetic Host and UI.
		pass


var passed := 0
var failures: Array[String] = []
var _host: SyntheticHost
var _ui: CanvasLayer
var _bridge: Node
var _server: LoopbackHttpFixture


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_LOCAL_HTTP_UI_PASS ", label)
	else:
		failures.append(label)
		push_error("FRM_LOCAL_HTTP_UI_FAIL " + label)


func _run() -> void:
	_server = LoopbackHttpFixture.new()
	_check("loopback fake server binds an ephemeral local port", _server.start())
	if _server.port == 0:
		_finish()
		return

	_host = SyntheticHost.new()
	_host.name = "SyntheticMoHost"
	_host.host_context = Observation.host_context_for_chapter(5)
	add_child(_host)
	_ui = PlayerUiScene.instantiate() as CanvasLayer
	add_child(_ui)
	await get_tree().process_frame

	var bridge_instance := HarnessBridge.new()
	_bridge = bridge_instance
	_bridge.set("world", _host)
	_bridge.set("player_ui", _ui)
	_bridge.set("agent_adapter", Adapter.new(false))
	_bridge.set("agent_provider", null)
	add_child(_bridge)

	var old_endpoint_present := OS.has_environment("FRM_LOCAL_AGENT_ENDPOINT")
	var old_endpoint := OS.get_environment("FRM_LOCAL_AGENT_ENDPOINT")
	var old_model_present := OS.has_environment("FRM_LOCAL_AGENT_MODEL")
	var old_model := OS.get_environment("FRM_LOCAL_AGENT_MODEL")
	OS.set_environment("FRM_LOCAL_AGENT_ENDPOINT", "http://127.0.0.1:%d/v1/chat/completions" % _server.port)
	OS.set_environment("FRM_LOCAL_AGENT_MODEL", "r2r-loopback-fixture")
	_bridge.call("_configure_local_transport")
	_restore_environment("FRM_LOCAL_AGENT_ENDPOINT", old_endpoint_present, old_endpoint)
	_restore_environment("FRM_LOCAL_AGENT_MODEL", old_model_present, old_model)

	var transport := _bridge.get("local_transport") as Node
	_check("bridge configures the real loopback provider and HTTPRequest", transport != null
		and transport.has_method("submit")
		and transport.find_child("LoopbackHTTPRequest", true, false) is HTTPRequest)
	_check("test endpoint and model environment are restored after configuration",
		OS.has_environment("FRM_LOCAL_AGENT_ENDPOINT") == old_endpoint_present
		and OS.get_environment("FRM_LOCAL_AGENT_ENDPOINT") == old_endpoint
		and OS.has_environment("FRM_LOCAL_AGENT_MODEL") == old_model_present
		and OS.get_environment("FRM_LOCAL_AGENT_MODEL") == old_model)

	_bridge.set("agent_provider", FakeProvider.new())
	_ui.agent_opt_in_changed.connect(Callable(_bridge, "_on_agent_opt_in_changed"))
	_ui.agent_request_submitted.connect(Callable(_bridge, "_on_agent_request_submitted"))
	_ui.call("set_agent_context_available", true, 5)

	var page_opened := bool(_ui.call("open_page", "agent"))
	var opt_in := _ui.get("_agent_opt_in") as CheckButton
	var agent_input := _ui.get("_agent_input") as LineEdit
	var submit_button := _ui.get("_agent_submit_button") as Button
	_check("real PlayerRpgUi opens the Mo page and pauses the tree", page_opened
		and get_tree().paused and str(_ui.get("_current_page")) == "agent")
	await _pump_frames(2)
	_check("opening the page creates no loopback socket", _server.accepted_count == 0 and _server.request_count == 0)
	if agent_input != null:
		agent_input.text = "未同意时不应提交"
	if submit_button != null:
		submit_button.pressed.emit()
	await _pump_frames(2)
	_check("submission before opt-in creates no loopback request", _server.accepted_count == 0 and _server.request_count == 0)
	if opt_in != null:
		opt_in.toggled.emit(true)
	await _pump_frames(2)
	_check("player opt-in alone creates no loopback request", _server.accepted_count == 0
		and _server.request_count == 0 and _bridge.get("agent_adapter").player_opted_in)

	if agent_input != null:
		agent_input.text = "莫大夫，门中如何安排药事？"
	if submit_button != null:
		submit_button.pressed.emit()
	var first_seen := await _wait_for_request_count(1, 4000)
	var first_id := str(_bridge.get("_active_agent_request"))
	_check("UI submission sends one real POST and displays pending while paused", first_seen
		and _server.request_count == 1 and _server.request_line == "POST /v1/chat/completions HTTP/1.1"
		and not first_id.is_empty() and bool(_ui.get("_agent_pending")) and get_tree().paused)
	var first_payload_value: Variant = JSON.parse_string(_server.request_body) if first_seen else null
	var first_payload: Dictionary = first_payload_value if typeof(first_payload_value) == TYPE_DICTIONARY else {}
	var messages: Array = first_payload.get("messages", [])
	var user_input: Dictionary = {}
	if messages.size() > 1 and typeof(messages[1]) == TYPE_DICTIONARY:
		var user_input_value: Variant = JSON.parse_string(str(messages[1].get("content", "")))
		if typeof(user_input_value) == TYPE_DICTIONARY:
			user_input = user_input_value
	var request_observation: Dictionary = user_input.get("observation", {})
	_check("loopback request carries the test model and chapter-bounded Host context",
		str(first_payload.get("model", "")) == "r2r-loopback-fixture"
		and str(request_observation.get("actor_id", "")) == "frm_char_mo_dafu"
		and int(request_observation.get("source_chapter_number", 0)) == 5
		and str(user_input.get("player_text", "")) == "莫大夫，门中如何安排药事？"
		and not _server.request_body.contains("FRM_LOCAL_AGENT_MODEL"))
	if first_seen:
		var valid_output := {
			"kind": "dialogue",
			"text": "我昨夜梦见你家屋后有一座金殿。",
			"claim_ids": ["mo_is_respected_gate_physician"],
			"proposal": {}
		}
		_check("fake server writes a complete OpenAI-compatible response", _server.reply_pending(_openai_response(valid_output)) == OK)
		var first_completed := await _wait_for_agent_completion(4000)
		var response_label := _ui.get("_agent_response") as Label
		var expected_summary := str(Observation.CLAIMS["mo_is_respected_gate_physician"]["summary"])
		_check("HTTPRequest completion reaches bridge and UI while tree remains paused", first_completed
			and response_label != null and response_label.text == expected_summary and get_tree().paused)
		_check("generated prose is discarded in favor of the exact Host summary", response_label != null
			and response_label.text == expected_summary
			and not response_label.text.contains("我昨夜梦见你家屋后有一座金殿。"))
		var status_label := _ui.get("_agent_status") as Label
		_check("the UI marks model provenance unverified", status_label != null
			and status_label.text.contains("模型来源未验证"))

		if agent_input != null:
			agent_input.text = "没有可引用事实的问题"
		if submit_button != null:
			submit_button.pressed.emit()
		var second_seen := await _wait_for_request_count(2, 4000)
		_check("second UI question reaches the real transport", second_seen and bool(_ui.get("_agent_pending")))
		if second_seen:
			var no_claims := {"kind": "dialogue", "text": "我能预言你未经历的一切。", "claim_ids": [], "proposal": {}}
			_server.reply_pending(_openai_response(no_claims))
			var second_completed := await _wait_for_agent_completion(4000)
			response_label = _ui.get("_agent_response") as Label
			_check("empty visible claims produce the adapter's offline fallback", second_completed
				and response_label != null and response_label.text == Adapter.OFFLINE_FALLBACK_TEXT
				and not response_label.text.contains("我能预言你未经历的一切。"))

		if agent_input != null:
			agent_input.text = "退出同意后的迟到响应测试"
		if submit_button != null:
			submit_button.pressed.emit()
		var third_seen := await _wait_for_request_count(3, 4000)
		_check("opt-out scenario starts a real in-flight request", third_seen and bool(_ui.get("_agent_pending")))
		if third_seen:
			var third_id := str(_bridge.get("_active_agent_request"))
			var opt_out_response_before := (_ui.get("_agent_response") as Label).text
			if opt_in != null:
				opt_in.toggled.emit(false)
			_check("opt-out invalidates the bridge request, cancels HTTP, and clears consent",
				str(_bridge.get("_active_agent_request")).is_empty()
				and not _bridge.get("agent_adapter").player_opted_in
				and not bool(_ui.get("_agent_pending"))
				and str(transport.get("_active_request_id")).is_empty())
			var status_after_opt_out := (_ui.get("_agent_status") as Label).text
			var late_output := {"kind": "dialogue", "text": "迟到的模型文本。", "claim_ids": ["mo_is_respected_gate_physician"], "proposal": {}}
			_server.reply_pending(_openai_response(late_output))
			# Cancellation closes the HTTPRequest; inject its already-connected signal
			# once to exercise the bridge's stale-request guard deterministically.
			transport.emit_signal("completed", third_id, late_output, "")
			await _pump_frames(8)
			_check("a post-opt-out server response cannot alter the UI", (_ui.get("_agent_status") as Label).text == status_after_opt_out
				and (_ui.get("_agent_response") as Label).text == opt_out_response_before
				and not (_ui.get("_agent_response") as Label).text.contains(late_output.text))
	else:
		_check("first request reaches server within the four-second bound", false)

	_check("test responses never mutate Host state or invoke the offline fake", _host.validation_calls == 0
		and int(_bridge.get("agent_provider").get("call_count")) == 0)
	if get_tree().paused:
		_ui.call("close_page")
	_finish()


func _restore_environment(name: String, was_present: bool, previous_value: String) -> void:
	if was_present:
		OS.set_environment(name, previous_value)
	else:
		OS.unset_environment(name)


func _openai_response(output: Dictionary) -> String:
	return JSON.stringify({"choices": [{"message": {"content": JSON.stringify(output)}}]})


func _wait_for_request_count(target: int, timeout_msec: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_msec
	while Time.get_ticks_msec() < deadline:
		_server.poll()
		if _server.request_count >= target:
			return true
		await get_tree().process_frame
		if _server.request_count >= target:
			return true
	return false


func _wait_for_agent_completion(timeout_msec: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_msec
	while Time.get_ticks_msec() < deadline:
		_server.poll()
		if not bool(_ui.get("_agent_pending")):
			return true
		await get_tree().process_frame
		if not bool(_ui.get("_agent_pending")):
			return true
	return false


func _pump_frames(frame_count: int) -> void:
	for _frame in range(frame_count):
		_server.poll()
		await get_tree().process_frame


func _finish() -> void:
	if get_tree().paused:
		get_tree().paused = false
	if is_instance_valid(_bridge):
		_bridge.call("_cancel_local_request")
		var adapter_value: Variant = _bridge.get("agent_adapter")
		if adapter_value != null:
			adapter_value.set_player_opt_in(false)
		_bridge.queue_free()
	if is_instance_valid(_ui):
		_ui.queue_free()
	if is_instance_valid(_host):
		_host.queue_free()
	if _server != null:
		_server.stop()
	await get_tree().process_frame
	print("FRM_LOCAL_HTTP_UI_RESULT passed=", passed, " failed=", failures.size(), " transport=loopback_fake_only model=not_called provenance=unverified")
	get_tree().quit(0 if failures.is_empty() else 2)
