extends SceneTree

const Adapter = preload("res://scripts/agents/frm_scoped_agent_adapter.gd")
const Provider = preload("res://scripts/agents/frm_loopback_agent_provider.gd")

var passed: int = 0
var failed: Array[String] = []


class FakeHttpServer extends RefCounted:
	var server: TCPServer = TCPServer.new()
	var port: int = 0
	var request_count: int = 0
	var request_line: String = ""
	var request_headers: String = ""
	var request_body: String = ""
	var auto_respond: bool = true
	var response_status: int = 200
	var response_body: String = ""
	var redirect_location: String = ""
	var clients: Array[Dictionary] = []

	func start() -> bool:
		for attempt in range(100):
			var candidate: int = 40000 + (randi() % 20000)
			if server.listen(candidate, "127.0.0.1") == OK:
				port = candidate
				return true
		return false

	func poll() -> void:
		while server.is_connection_available():
			clients.append({"peer": server.take_connection(), "buffer": PackedByteArray()})
		var index: int = clients.size() - 1
		while index >= 0:
			var client: Dictionary = clients[index]
			var peer: StreamPeerTCP = client["peer"]
			var available: int = peer.get_available_bytes()
			if available > 0:
				var received: Array = peer.get_data(available)
				if int(received[0]) == OK:
					client["buffer"] = client["buffer"] + received[1]
					clients[index] = client
					if _request_is_complete(client["buffer"]):
						_handle_request(index)
						index -= 1
						continue
			if peer.get_status() == StreamPeerTCP.STATUS_NONE:
				clients.remove_at(index)
			index -= 1

	func _request_is_complete(buffer: PackedByteArray) -> bool:
		var separator: int = _header_end(buffer)
		if separator < 0:
			return false
		var header: String = buffer.slice(0, separator).get_string_from_ascii()
		var content_length: int = 0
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

	func _handle_request(index: int) -> void:
		var client: Dictionary = clients[index]
		var peer: StreamPeerTCP = client["peer"]
		var buffer: PackedByteArray = client["buffer"]
		var separator: int = _header_end(buffer)
		var header: String = buffer.slice(0, separator).get_string_from_ascii()
		var body_bytes: PackedByteArray = buffer.slice(separator + 4, buffer.size())
		request_line = header.split("\r\n")[0]
		request_headers = header
		request_body = body_bytes.get_string_from_utf8()
		request_count += 1
		if auto_respond:
			var reason: String = "Found" if response_status == 302 else "OK"
			var response := "HTTP/1.1 %d %s\r\n" % [response_status, reason]
			if not redirect_location.is_empty():
				response += "Location: %s\r\n" % redirect_location
			response += "Content-Type: application/json\r\n"
			response += "Content-Length: %d\r\nConnection: close\r\n\r\n" % response_body.to_utf8_buffer().size()
			response += response_body
			peer.put_data(response.to_utf8_buffer())
			peer.disconnect_from_host()
			clients.remove_at(index)

	func stop() -> void:
		for client: Dictionary in clients:
			(client["peer"] as StreamPeerTCP).disconnect_from_host()
		clients.clear()
		server.stop()


func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("FRM_LOOPBACK_PASS ", label)
	else:
		failed.append(label)
		push_error("FRM_LOOPBACK_FAIL " + label)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	await _test_configuration_rejects_non_loopback()
	await _test_request_body_cap()
	await _test_success_schema_and_adapter_handoff()
	await _test_redirect_is_not_followed()
	await _test_cancel_aborts_and_completes_once()
	await _test_tree_exit_completes_once()
	await _test_deadline_and_response_cap()
	await _test_http_error_is_sanitized()
	print("FRM_LOOPBACK_RESULT passed=", passed, " failed=", failed.size())
	quit(0 if failed.is_empty() else 2)


func _test_configuration_rejects_non_loopback() -> void:
	var provider = Provider.new()
	root.add_child(provider)
	check("provider has no usable endpoint before explicit configuration",
		provider.submit(_minimal_request()) == ERR_UNCONFIGURED)
	var rejected_urls: Array[String] = [
		"https://127.0.0.1:1234",
		"http://localhost:1234",
		"http://127.0.0.2:1234",
		"http://127.0.0.1",
		"http://127.0.0.1:1234?token=x",
		"http://127.0.0.1:1234#fragment",
		"http://user@127.0.0.1:1234",
		"http://[::1]",
		"http://[::1]:1234?x=1"
	]
	var all_rejected: bool = true
	for endpoint: String in rejected_urls:
		if provider.configure(endpoint, "test-model") == OK:
			all_rejected = false
	check("scheme, host, explicit port, userinfo, query, and fragment limits reject invalid URLs",
		all_rejected)
	check("literal IPv6 loopback with explicit port is accepted by validation",
		provider.configure("http://[::1]:1234", "test-model") == OK)
	provider.queue_free()
	await process_frame


func _test_success_schema_and_adapter_handoff() -> void:
	var server := FakeHttpServer.new()
	check("local fake server binds only IPv4 loopback", server.start())
	if server.port == 0:
		return
	var output := {"kind": "dialogue", "text": "可以先练习草人。", "claim_ids": [], "proposal": {}}
	server.response_body = _openai_response(output)
	var provider = Provider.new()
	root.add_child(provider)
	check("provider and HTTPRequest process during a paused game tree",
		provider.process_mode == Node.PROCESS_MODE_ALWAYS
		and provider.get_node("LoopbackHTTPRequest").process_mode == Node.PROCESS_MODE_ALWAYS)
	check("base loopback URL configures without a network probe",
		provider.configure("http://127.0.0.1:%d" % server.port, "local-fake-model") == OK)
	var adapter = Adapter.new(true)
	var started: Dictionary = adapter.begin_request(_child_context(), "今天学什么？", Time.get_ticks_msec(), 5000)
	var request: Dictionary = started.get("request", {})
	request["api_key"] = "DO_NOT_FORWARD_TEST_SECRET"
	check("adapter creates the expected async request envelope", not request.is_empty()
		and request.has("observation") and request.has("output_contract") and request.has("deadline_msec"))
	var events: Array[Dictionary] = []
	provider.completed.connect(func(id: String, raw: Dictionary, error: String) -> void:
		events.append({"id": id, "output": raw, "error": error})
	)
	paused = true
	check("submit accepts exactly one bounded request", provider.submit(request) == OK
		and provider.submit(request) == ERR_BUSY)
	var completed: bool = await _pump_until(func() -> bool: return not events.is_empty(), [server], 3000)
	paused = false
	check("accepted request completes", completed)
	check("successful response is emitted once as the original typed dictionary",
		events.size() == 1 and events[0].get("id", "") == request.get("request_id", "")
		and events[0].get("output", {}) == output and events[0].get("error", "") == "")
	check("one request reaches the configured loopback path only",
		server.request_count == 1 and server.request_line.begins_with("POST /v1/chat/completions HTTP/1.1"))
	var body_value: Variant = JSON.parse_string(server.request_body)
	var messages: Array = body_value.get("messages", []) if typeof(body_value) == TYPE_DICTIONARY else []
	var user_payload: Variant = JSON.parse_string(str(messages[1].get("content", ""))) if messages.size() > 1 else null
	check("request carries a strict typed JSON schema using supported anyOf",
		typeof(body_value) == TYPE_DICTIONARY
		and body_value.get("model", "") == "local-fake-model"
		and body_value.get("response_format", {}).get("type", "") == "json_schema"
		and server.request_body.findn("anyOf") >= 0
		and server.request_body.findn("oneOf") < 0)
	check("provider omits credentials from headers and unrelated request fields",
		server.request_headers.to_lower().find("authorization:") < 0
		and server.request_body.find("DO_NOT_FORWARD_TEST_SECRET") < 0)
	check("child-stage and visible-claim contract reach transport unchanged",
		typeof(user_payload) == TYPE_DICTIONARY
		and user_payload.get("observation", {}).get("player", {}).get("age_stage", "") == "child"
		and user_payload.get("output_contract", {}).get("use_only_visible_claim_ids", false)
		and user_payload.get("output_contract", {}).get("no_world_mutation", false))
	var adapter_response = adapter.call(
		"receive_provider_result",
		str(events[0].get("id", "")), events[0].get("output", {}), Time.get_ticks_msec()
	)
	check("adapter remains the authority that accepts and validates returned output",
		adapter_response.status == "completed" and adapter_response.text == output["text"])
	server.stop()
	provider.queue_free()
	await process_frame


func _test_request_body_cap() -> void:
	var server := FakeHttpServer.new()
	check("request-cap fake server binds loopback", server.start())
	if server.port == 0:
		return
	var provider = Provider.new()
	root.add_child(provider)
	provider.configure("http://127.0.0.1:%d" % server.port, "local-fake-model")
	var oversized: Dictionary = _minimal_request()
	oversized["observation"] = {"large_field": "x".repeat(70000)}
	var completed_count: int = 0
	provider.completed.connect(func(_id: String, _output: Dictionary, _error: String) -> void:
		completed_count += 1
	)
	check("oversized request is rejected before dispatch without completion signal",
		provider.submit(oversized) == ERR_INVALID_PARAMETER and completed_count == 0)
	for frame in range(5):
		server.poll()
		await process_frame
	check("request byte cap prevents any HTTP request", server.request_count == 0 and completed_count == 0)
	server.stop()
	provider.queue_free()
	await process_frame


func _test_redirect_is_not_followed() -> void:
	var redirect_server := FakeHttpServer.new()
	var target_server := FakeHttpServer.new()
	check("redirect and target fakes bind loopback", redirect_server.start() and target_server.start())
	if redirect_server.port == 0 or target_server.port == 0:
		return
	redirect_server.response_status = 302
	redirect_server.redirect_location = "http://127.0.0.1:%d/redirect-target" % target_server.port
	var provider = Provider.new()
	root.add_child(provider)
	check("redirect test configures the explicit local endpoint",
		provider.configure("http://127.0.0.1:%d/custom" % redirect_server.port, "local-fake-model") == OK)
	var events: Array[Dictionary] = []
	provider.completed.connect(func(id: String, output: Dictionary, error: String) -> void:
		events.append({"id": id, "output": output, "error": error})
	)
	check("redirect request is accepted", provider.submit(_minimal_request()) == OK)
	var completed: bool = await _pump_until(func() -> bool: return not events.is_empty(),
		[redirect_server, target_server], 3000)
	var redirect_error: String = str(events[0].get("error", "")) if not events.is_empty() else ""
	check("redirect response completes with a sanitized transport status", completed
		and (redirect_error.begins_with("http_status_") or redirect_error.begins_with("transport_error_"))
		and events[0].get("output", {}) == {})
	check("HTTP transport sends one request and never follows redirect",
		redirect_server.request_count == 1 and target_server.request_count == 0
		and redirect_server.request_line.begins_with("POST /custom HTTP/1.1"))
	redirect_server.stop()
	target_server.stop()
	provider.queue_free()
	await process_frame


func _test_cancel_aborts_and_completes_once() -> void:
	var server := FakeHttpServer.new()
	check("cancel fake server binds loopback", server.start())
	if server.port == 0:
		return
	server.auto_respond = false
	var provider = Provider.new()
	root.add_child(provider)
	provider.configure("http://127.0.0.1:%d" % server.port, "local-fake-model")
	var events: Array[Dictionary] = []
	provider.completed.connect(func(id: String, output: Dictionary, error: String) -> void:
		events.append({"id": id, "output": output, "error": error})
	)
	check("slow request is accepted", provider.submit(_minimal_request()) == OK)
	var received: bool = await _pump_until(func() -> bool: return server.request_count > 0, [server], 3000)
	check("fake receives the request before cancellation", received and server.request_count == 1)
	provider.cancel()
	provider.cancel()
	check("cancel aborts in-flight work and signals one sanitized terminal result",
		events.size() == 1 and events[0].get("error", "") == "cancelled"
		and events[0].get("output", {}) == {})
	for frame in range(5):
		server.poll()
		await process_frame
	check("aborted request produces no duplicate late completion", events.size() == 1)
	server.stop()
	provider.queue_free()
	await process_frame


func _test_tree_exit_completes_once() -> void:
	var server := FakeHttpServer.new()
	check("tree-exit fake server binds loopback", server.start())
	if server.port == 0:
		return
	server.auto_respond = false
	var provider = Provider.new()
	root.add_child(provider)
	provider.configure("http://127.0.0.1:%d" % server.port, "local-fake-model")
	var events: Array[Dictionary] = []
	provider.completed.connect(func(id: String, output: Dictionary, error: String) -> void:
		events.append({"id": id, "output": output, "error": error})
	)
	check("tree-exit request is accepted", provider.submit(_minimal_request()) == OK)
	var received: bool = await _pump_until(func() -> bool: return server.request_count > 0, [server], 3000)
	check("fake receives request before provider leaves tree", received and server.request_count == 1)
	provider.queue_free()
	await process_frame
	check("provider removal aborts request and emits one terminal result",
		events.size() == 1 and events[0].get("error", "") == "provider_removed"
		and events[0].get("output", {}) == {})
	server.stop()


func _test_http_error_is_sanitized() -> void:
	var server := FakeHttpServer.new()
	check("HTTP error fake binds loopback", server.start())
	if server.port == 0:
		return
	server.response_status = 500
	server.response_body = "sensitive upstream detail must not escape"
	var provider = Provider.new()
	root.add_child(provider)
	provider.configure("http://127.0.0.1:%d" % server.port, "local-fake-model")
	var events: Array[Dictionary] = []
	provider.completed.connect(func(id: String, output: Dictionary, error: String) -> void:
		events.append({"id": id, "output": output, "error": error})
	)
	check("HTTP error request is accepted", provider.submit(_minimal_request()) == OK)
	var completed: bool = await _pump_until(func() -> bool: return not events.is_empty(), [server], 3000)
	check("HTTP error drops body and returns only status metadata", completed
		and events.size() == 1 and events[0].get("error", "") == "http_status_500"
		and not str(events[0]).contains("sensitive upstream detail"))
	server.stop()
	provider.queue_free()
	await process_frame


func _test_deadline_and_response_cap() -> void:
	var bounded_server := FakeHttpServer.new()
	check("bounded-timeout fake server binds loopback", bounded_server.start())
	if bounded_server.port == 0:
		return
	bounded_server.auto_respond = false
	var bounded_provider = Provider.new()
	root.add_child(bounded_provider)
	bounded_provider.configure("http://127.0.0.1:%d" % bounded_server.port, "local-fake-model")
	var far_future_request: Dictionary = _minimal_request()
	far_future_request["deadline_msec"] = Time.get_ticks_msec() + 120000
	check("far-future request is accepted", bounded_provider.submit(far_future_request) == OK)
	var http_request: HTTPRequest = bounded_provider.get_node("LoopbackHTTPRequest")
	check("transport timeout is capped independently of the adapter deadline",
		http_request.timeout > 0.0 and http_request.timeout <= 30.0)
	bounded_provider.cancel()
	bounded_server.stop()
	bounded_provider.queue_free()
	await process_frame

	var slow_server := FakeHttpServer.new()
	check("deadline fake server binds loopback", slow_server.start())
	if slow_server.port == 0:
		return
	slow_server.auto_respond = false
	var provider = Provider.new()
	root.add_child(provider)
	provider.configure("http://127.0.0.1:%d" % slow_server.port, "local-fake-model")
	var timeout_events: Array[Dictionary] = []
	provider.completed.connect(func(id: String, output: Dictionary, error: String) -> void:
		timeout_events.append({"id": id, "output": output, "error": error})
	)
	var short_request: Dictionary = _minimal_request()
	short_request["deadline_msec"] = Time.get_ticks_msec() + 150
	check("short-deadline request is accepted", provider.submit(short_request) == OK)
	var timed_out: bool = await _pump_until(func() -> bool: return not timeout_events.is_empty(), [slow_server], 2000)
	check("HTTPRequest timeout follows adapter deadline and returns no body",
		timed_out and timeout_events.size() == 1 and not timeout_events[0].get("error", "").is_empty()
		and timeout_events[0].get("output", {}) == {})
	slow_server.stop()
	provider.queue_free()
	await process_frame

	var oversized_server := FakeHttpServer.new()
	check("response-cap fake server binds loopback", oversized_server.start())
	if oversized_server.port == 0:
		return
	oversized_server.response_body = "x".repeat(70000)
	var capped_provider = Provider.new()
	root.add_child(capped_provider)
	capped_provider.configure("http://127.0.0.1:%d" % oversized_server.port, "local-fake-model")
	var capped_events: Array[Dictionary] = []
	capped_provider.completed.connect(func(id: String, output: Dictionary, error: String) -> void:
		capped_events.append({"id": id, "output": output, "error": error})
	)
	check("oversized response request is accepted", capped_provider.submit(_minimal_request()) == OK)
	var capped: bool = await _pump_until(func() -> bool: return not capped_events.is_empty(),
		[oversized_server], 3000)
	check("response byte cap rejects large bodies with sanitized error",
		capped and capped_events.size() == 1 and not capped_events[0].get("error", "").is_empty()
		and capped_events[0].get("output", {}) == {}
		and not str(capped_events[0]).contains("x".repeat(200)))
	oversized_server.stop()
	capped_provider.queue_free()
	await process_frame


func _pump_until(predicate: Callable, servers: Array, timeout_msec: int) -> bool:
	var deadline: int = Time.get_ticks_msec() + timeout_msec
	while Time.get_ticks_msec() < deadline:
		for server in servers:
			server.poll()
		if bool(predicate.call()):
			return true
		await process_frame
	return bool(predicate.call())


func _minimal_request() -> Dictionary:
	return {
		"request_id": "frm-test-1",
		"observation": {"player": {"age_stage": "child"}, "visible_claim_ids": ["claim_visible"]},
		"player_text": "今天学什么？",
		"output_contract": {"allowed_kinds": ["dialogue", "proposal"], "use_only_visible_claim_ids": true,
			"no_world_mutation": true, "player_text_is_not_world_evidence": true},
		"deadline_msec": Time.get_ticks_msec() + 5000
	}


func _child_context() -> Dictionary:
	return {
		"actor_id": "frm_char_mo_dafu",
		"timepoint_id": "frm_t2_shenshou_training",
		"source_chapter_number": 6,
		"beat_id": "frm_beat_first_instructions",
		"game_chapter_id": "frm_seven_mystic_gate",
		"player_id": "frm_char_han_li",
		"player_age_stage": "child"
	}


func _openai_response(output: Dictionary) -> String:
	return JSON.stringify({"choices": [{"message": {"content": JSON.stringify(output)}}]})
