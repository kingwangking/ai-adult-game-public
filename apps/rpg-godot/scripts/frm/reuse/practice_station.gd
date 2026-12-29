class_name FRMPracticeStation
extends VBoxContainer
## Optional technical practice consumer. It emits intent, never commits Host state.
signal event_requested(event_id: String)
@export var profile: FRMPracticeProfile
@export var request_event := "frm_event_formula_assessment"
@export var world_path: NodePath
var session: FRMPracticeSession
var _world: FRMWorldLevel
var _conductor: NPSConductor
var _locked_player: PlayerEntity
var _prior_input_enabled := true
var _request_armed := true
var _read_committed: Callable
var _elapsed := 0.0
var _feedback: Label

func _ready() -> void:
	session = FRMPracticeSession.new(profile)
	_feedback = Label.new()
	_feedback.text = "技术练习 · Space 合拍 · 结果仍由 Host 确认"
	add_child(_feedback)
	var start := Button.new()
	start.text = "开始练习"
	start.pressed.connect(begin)
	add_child(start)
	var request := Button.new()
	request.text = "请求已批准演出"
	request.pressed.connect(request_result)
	add_child(request)
	var cancel := Button.new()
	cancel.text = "结束练习"
	cancel.pressed.connect(cancel_practice)
	add_child(cancel)
	if not world_path.is_empty(): bind_world(get_node_or_null(world_path) as FRMWorldLevel)

func bind_world(world: FRMWorldLevel) -> bool:
	if is_instance_valid(_conductor) and _conductor.ended.is_connected(_on_ended):
		_conductor.ended.disconnect(_on_ended)
	_world = world
	_conductor = world.get_node_or_null("NPSConductor") as NPSConductor if is_instance_valid(world) else null
	if _conductor == null:
		_read_committed = Callable()
		return false
	bind_read_model(world._host_story_event_committed)
	_conductor.ended.connect(_on_ended)
	return true

func _on_ended(event_id: String, _outcome: String) -> void:
	if session.pending_event == event_id:
		acknowledge_request()
		_feedback.text = "演出已返回 · 结果以 Host 记录为准"

func bind_read_model(read_committed: Callable) -> void:
	_read_committed = read_committed

func begin() -> bool:
	if is_instance_valid(_conductor) and _conductor.active: return false
	_elapsed = 0.0
	if not session.begin(): return false
	var focus := get_viewport().gui_get_focus_owner()
	if focus != null and is_ancestor_of(focus): focus.release_focus()
	var player := Globals.get_player(1) as PlayerEntity
	if is_instance_valid(_world) and is_instance_valid(player) and _world.is_ancestor_of(player) and not is_instance_valid(_locked_player):
		_locked_player = player
		_prior_input_enabled = player.input_enabled
		player.input_enabled = false
	return true

func _release_input() -> void:
	if is_instance_valid(_locked_player): _locked_player.input_enabled = _prior_input_enabled
	_locked_player = null

func cancel_practice() -> void:
	if session != null: session.cancel()
	_release_input()
	if _feedback != null: _feedback.text = "练习结束 · 未改剧情结果"

func _exit_tree() -> void:
	_release_input()

func _process(delta: float) -> void:
	if session != null and session.pending_event.is_empty() and not Input.is_action_pressed("ui_accept") and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_request_armed = true
	if session == null or not session.active:
		return
	_elapsed += delta
	if _elapsed >= session.profile.beat_timeout:
		breath(false)

func _unhandled_key_input(event: InputEvent) -> void:
	if session != null and session.active and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_SPACE:
		breath(session.is_on_time(_elapsed))
		get_viewport().set_input_as_handled()

func breath(on_time: bool) -> bool:
	var accepted := session.record_breath(on_time)
	if not session.active: _release_input()
	_elapsed = 0.0
	_feedback.text = "呼吸 %d/%d · 合拍 %d · 尚无剧情结算" % [session.beat, session.profile.breath_count, session.hits]
	return accepted

func request_result() -> bool:
	if not _request_armed: return false
	if session.active or session.beat != session.profile.breath_count:
		_feedback.text = "先完成本轮练习，再请求演出。"
		return false
	if not session.request(request_event, _read_committed, is_instance_valid(_conductor) and _conductor.active):
		_feedback.text = "请求未接受：请确认 Host 前置条件、事件绑定及当前演出是否结束。"
		return false
	_request_armed = false
	event_requested.emit(request_event)
	if is_instance_valid(_world):
		_world.story_beat_requested.emit(request_event, _world.map_id)
		_confirm_started.call_deferred()
	return true

func _confirm_started() -> void:
	await get_tree().process_frame
	if not is_instance_valid(_conductor) or not _conductor.active:
		acknowledge_request()
		_feedback.text = "演出未启动 · 可重试，进度未由练习组件结算"

func acknowledge_request() -> void:
	session.release_request()
	# Finishing a Stage can restore this button's focus before the same Enter
	# key-up arrives. Require release before accepting another presentation.
	_request_armed = not Input.is_action_pressed("ui_accept") and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
