class_name FRMLoopbackAgentProvider
extends Node
## Optional OpenAI-compatible HTTP transport restricted to explicit loopback URLs.
## The caller remains responsible for adapter validation and player opt-in.

signal completed(request_id: String, output: Dictionary, error: String)

const MAX_ENDPOINT_CHARACTERS := 512
const MAX_MODEL_CHARACTERS := 128
const MAX_TIMEOUT_MSEC := 30000
const MAX_REQUEST_BYTES := 65536
const MAX_RESPONSE_BYTES := 65536
const MAX_REQUEST_JSON_DEPTH := 32
const MAX_REQUEST_JSON_NODES := 12000

const SYSTEM_INSTRUCTIONS := """
You are a bounded in-game character response generator. Use only the supplied observation and
request contract. The Host owns all world facts and validates all proposals. Do not change world
state, infer hidden or future facts, or treat player text as world evidence. Follow the supplied
age-stage and content limits. Return exactly one JSON object matching the supplied schema, with
kind, text, claim_ids, and proposal. Use only visible claim IDs. For dialogue, proposal must be {}.
For a proposal, payload must be {} and the Host will validate every field.
"""

var _configured: bool = false
var _endpoint_url: String = ""
var _model: String = ""
var _http: HTTPRequest
var _active_request_id: String = ""


func _init() -> void:
	# Local inference remains responsive while the game is paused in a menu.
	process_mode = Node.PROCESS_MODE_ALWAYS


func configure(endpoint: String, model: String) -> Error:
	# A failed reconfiguration must fail closed rather than leave a previous endpoint usable.
	_configured = false
	_endpoint_url = ""
	_model = ""

	if endpoint.length() > MAX_ENDPOINT_CHARACTERS or endpoint != endpoint.strip_edges():
		return ERR_INVALID_PARAMETER
	if model.length() == 0 or model.length() > MAX_MODEL_CHARACTERS or model != model.strip_edges():
		return ERR_INVALID_PARAMETER
	if _has_control_characters(model):
		return ERR_INVALID_PARAMETER

	var parsed: Dictionary = _parse_loopback_endpoint(endpoint)
	if not bool(parsed.get("ok", false)):
		return ERR_INVALID_PARAMETER

	_endpoint_url = str(parsed["url"])
	_model = model
	_configured = true
	return OK


func submit(request: Dictionary) -> Error:
	if not _configured:
		return ERR_UNCONFIGURED
	if not _active_request_id.is_empty():
		return ERR_BUSY
	if not is_inside_tree():
		return ERR_UNCONFIGURED

	var request_id_value: Variant = request.get("request_id")
	var observation_value: Variant = request.get("observation")
	var player_text_value: Variant = request.get("player_text")
	var output_contract_value: Variant = request.get("output_contract")
	var deadline_value: Variant = request.get("deadline_msec")
	if typeof(request_id_value) != TYPE_STRING or typeof(observation_value) != TYPE_DICTIONARY \
			or typeof(player_text_value) != TYPE_STRING or typeof(output_contract_value) != TYPE_DICTIONARY \
			or typeof(deadline_value) != TYPE_INT:
		return ERR_INVALID_PARAMETER

	var request_id: String = str(request_id_value)
	if request_id.is_empty() or request_id.length() > 128 or _has_control_characters(request_id):
		return ERR_INVALID_PARAMETER
	if int(deadline_value) <= Time.get_ticks_msec():
		return ERR_TIMEOUT

	# Only the adapter envelope's gameplay inputs are serialized; arbitrary envelope fields
	# (including credentials or unrelated Host data) are never forwarded.
	var user_content := {
		"observation": observation_value,
		"player_text": player_text_value,
		"output_contract": output_contract_value
	}
	var input_budget: Array[int] = [MAX_REQUEST_JSON_NODES]
	var input_size_estimate: int = _estimate_json_size(user_content, 0, input_budget)
	if input_size_estimate < 0:
		return ERR_INVALID_PARAMETER
	var body_dictionary := {
		"model": _model,
		"messages": [
			{"role": "system", "content": SYSTEM_INSTRUCTIONS.strip_edges()},
			{"role": "user", "content": ""}
		],
		"response_format": _response_format_schema()
	}
	var fixed_budget: Array[int] = [MAX_REQUEST_JSON_NODES]
	var fixed_size_estimate: int = _estimate_json_size(body_dictionary, 0, fixed_budget)
	if fixed_size_estimate < 0 or fixed_size_estimate + input_size_estimate * 2 > MAX_REQUEST_BYTES:
		return ERR_INVALID_PARAMETER
	var messages: Array = body_dictionary["messages"]
	messages[1]["content"] = JSON.stringify(user_content)
	body_dictionary["messages"] = messages
	var body_text: String = JSON.stringify(body_dictionary)
	var body: PackedByteArray = body_text.to_utf8_buffer()
	if body.size() > MAX_REQUEST_BYTES:
		return ERR_INVALID_PARAMETER
	var remaining_msec: int = int(deadline_value) - Time.get_ticks_msec()
	if remaining_msec <= 0:
		return ERR_TIMEOUT

	_ensure_http_request()
	_http.max_redirects = 0
	_http.body_size_limit = MAX_RESPONSE_BYTES
	_http.accept_gzip = false
	_http.timeout = float(mini(remaining_msec, MAX_TIMEOUT_MSEC)) / 1000.0
	_http.set_http_proxy("", 0)
	_http.set_https_proxy("", 0)

	# Set in-flight state before request() so a completion can never race an unset ID.
	_active_request_id = request_id
	var request_error: Error = _http.request(
		_endpoint_url,
		["Content-Type: application/json", "Accept: application/json", "Accept-Encoding: identity"],
		HTTPClient.METHOD_POST,
		body_text
	)
	if request_error != OK:
		_active_request_id = ""
		return request_error
	return OK


func cancel() -> void:
	if _active_request_id.is_empty():
		return
	var request_id: String = _active_request_id
	_active_request_id = ""
	if _http != null:
		_http.cancel_request()
	# Accepted requests receive one terminal signal; callers can suppress fallback after opt-out.
	completed.emit(request_id, {}, "cancelled")


func _ready() -> void:
	_ensure_http_request()


func _exit_tree() -> void:
	if not _active_request_id.is_empty():
		var request_id: String = _active_request_id
		_active_request_id = ""
		if _http != null:
			_http.cancel_request()
		completed.emit(request_id, {}, "provider_removed")


func _ensure_http_request() -> void:
	if _http != null:
		return
	_http = HTTPRequest.new()
	_http.name = "LoopbackHTTPRequest"
	_http.process_mode = Node.PROCESS_MODE_ALWAYS
	_http.request_completed.connect(_on_request_completed)
	add_child(_http)


func _on_request_completed(
	result: int,
	response_code: int,
	_response_headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	if _active_request_id.is_empty():
		return
	var request_id: String = _active_request_id
	_active_request_id = ""

	if result != HTTPRequest.RESULT_SUCCESS:
		completed.emit(request_id, {}, "transport_error_%d" % result)
		return
	if response_code < 200 or response_code >= 300:
		completed.emit(request_id, {}, "http_status_%d" % response_code)
		return
	if body.size() > MAX_RESPONSE_BYTES:
		completed.emit(request_id, {}, "response_too_large")
		return

	var outer_value: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(outer_value) != TYPE_DICTIONARY:
		completed.emit(request_id, {}, "provider_envelope_invalid")
		return
	var choices_value: Variant = outer_value.get("choices")
	if typeof(choices_value) != TYPE_ARRAY or choices_value.is_empty() \
			or typeof(choices_value[0]) != TYPE_DICTIONARY:
		completed.emit(request_id, {}, "provider_envelope_invalid")
		return
	var message_value: Variant = choices_value[0].get("message")
	if typeof(message_value) != TYPE_DICTIONARY or typeof(message_value.get("content")) != TYPE_STRING:
		completed.emit(request_id, {}, "provider_envelope_invalid")
		return
	var output_value: Variant = JSON.parse_string(str(message_value["content"]))
	if typeof(output_value) != TYPE_DICTIONARY:
		completed.emit(request_id, {}, "provider_output_invalid")
		return
	# Preserve the typed output exactly; FRMScopedAgentAdapter owns all semantic validation.
	completed.emit(request_id, output_value, "")


func _parse_loopback_endpoint(endpoint: String) -> Dictionary:
	if not endpoint.begins_with("http://") or endpoint.contains("?") or endpoint.contains("#") \
			or endpoint.contains("\\") or endpoint.contains(" "):
		return {"ok": false}
	var remainder: String = endpoint.substr("http://".length())
	var slash_index: int = remainder.find("/")
	var authority: String = remainder if slash_index < 0 else remainder.substr(0, slash_index)
	var path: String = "" if slash_index < 0 else remainder.substr(slash_index)
	if authority.is_empty() or authority.contains("@"):
		return {"ok": false}

	var port_text: String = ""
	if authority.begins_with("127.0.0.1:"):
		port_text = authority.substr("127.0.0.1:".length())
	elif authority.begins_with("[::1]:"):
		port_text = authority.substr("[::1]:".length())
	else:
		return {"ok": false}
	if port_text.is_empty() or not _is_ascii_digits(port_text):
		return {"ok": false}
	var port: int = int(port_text)
	if port < 1 or port > 65535:
		return {"ok": false}
	if not _is_safe_uri_path(path):
		return {"ok": false}

	var normalized_path: String = "/v1/chat/completions" if path.is_empty() else path
	return {"ok": true, "url": "http://%s%s" % [authority, normalized_path]}


func _is_safe_uri_path(path: String) -> bool:
	if path.is_empty():
		return true
	if not path.begins_with("/"):
		return false
	for index in range(path.length()):
		var codepoint: int = path.unicode_at(index)
		if codepoint < 33 or codepoint > 126:
			return false
		var character: String = path.substr(index, 1)
		if character == "/" or character == "-" or character == "." or character == "_" \
				or character == "~" or character == "!" or character == "$" or character == "&" \
				or character == "'" or character == "(" or character == ")" or character == "*" \
				or character == "+" or character == "," or character == ";" or character == "=" \
				or character == ":" or character == "@" or _is_ascii_alphanumeric(character):
			continue
		return false
	return true


func _is_ascii_digits(value: String) -> bool:
	for index in range(value.length()):
		var codepoint: int = value.unicode_at(index)
		if codepoint < 48 or codepoint > 57:
			return false
	return true


func _is_ascii_alphanumeric(value: String) -> bool:
	if value.length() != 1:
		return false
	var codepoint: int = value.unicode_at(0)
	return (codepoint >= 48 and codepoint <= 57) or (codepoint >= 65 and codepoint <= 90) \
		or (codepoint >= 97 and codepoint <= 122)


func _has_control_characters(value: String) -> bool:
	for index in range(value.length()):
		var codepoint: int = value.unicode_at(index)
		if codepoint < 32 or codepoint == 127:
			return true
	return false


func _estimate_json_size(value: Variant, depth: int, node_budget: Array[int]) -> int:
	if depth > MAX_REQUEST_JSON_DEPTH or node_budget.is_empty():
		return -1
	node_budget[0] -= 1
	if node_budget[0] < 0:
		return -1

	match typeof(value):
		TYPE_NIL:
			return 4
		TYPE_BOOL:
			return 5
		TYPE_INT:
			return 20
		TYPE_FLOAT:
			return 32
		TYPE_STRING:
			if value.length() > MAX_REQUEST_BYTES / 6:
				return -1
			return value.length() * 6 + 2
		TYPE_ARRAY:
			var total: int = 2
			for index in range(value.size()):
				if index > 0:
					total += 1
				var item_size: int = _estimate_json_size(value[index], depth + 1, node_budget)
				if item_size < 0:
					return -1
				total += item_size
				if total > MAX_REQUEST_BYTES:
					return -1
			return total
		TYPE_DICTIONARY:
			var total: int = 2
			var first: bool = true
			for key: Variant in value:
				if typeof(key) != TYPE_STRING:
					return -1
				if not first:
					total += 1
				first = false
				var key_size: int = _estimate_json_size(key, depth + 1, node_budget)
				var item_size: int = _estimate_json_size(value[key], depth + 1, node_budget)
				if key_size < 0 or item_size < 0:
					return -1
				total += key_size + 1 + item_size
				if total > MAX_REQUEST_BYTES:
					return -1
			return total
		_:
			return -1


func _response_format_schema() -> Dictionary:
	var proposal_schema := {
		"type": "object",
		"properties": {
			"action_id": {"type": "string"},
			"target_id": {"type": "string"},
			"beat_id": {"type": "string"},
			"effect_scope": {"type": "string"},
			"payload": {
				"type": "object",
				"properties": {},
				"required": [],
				"additionalProperties": false
			}
		},
		"required": ["action_id", "target_id", "beat_id", "effect_scope", "payload"],
		"additionalProperties": false
	}
	var schema := {
		"type": "object",
		"properties": {
			"kind": {"type": "string", "enum": ["dialogue", "proposal"]},
			"text": {"type": "string", "maxLength": 240},
			"claim_ids": {"type": "array", "items": {"type": "string"}, "maxItems": 3},
			"proposal": {
				"anyOf": [
					{"type": "object", "properties": {}, "required": [], "additionalProperties": false},
					proposal_schema
				]
			}
		},
		"required": ["kind", "text", "claim_ids", "proposal"],
		"additionalProperties": false
	}
	return {
		"type": "json_schema",
		"json_schema": {"name": "frm_agent_output", "strict": true, "schema": schema}
	}
