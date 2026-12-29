class_name NPSConductor
extends CanvasLayer
## Central controller only owns Stage lifecycle and Host handoff, never a media type.
signal started(event_id: String)
## "completed"/"skipped" are emitted ONLY after Host durable COMMITTED receipt.
signal ended(event_id: String, outcome: String)
signal observed_checkpoint(checkpoint_id: String)
signal checkpoint_receipt(checkpoint_id: String, host_result: Dictionary)
signal host_resolution(host_result: Dictionary)
signal recovery_required(reason: String, event_id: String)
signal presentation_pending(event_id: String, reason: String)
signal presentation_failed(event_id: String, reason: String)
signal return_requested(marker_id: String)

@export var sample_stages: Array[PackedScene] = []
var active: bool = false
var current: NPSStage
var event_id: String = ""
var scenes: Array[PackedScene] = []
var _display_media: Array[Resource] = []
var stage_index: int = -1
var epoch: int = 0
var was_paused: bool = false
var recovery_code: String = ""
var _ledger: NPSOutcomeLedger
var _activation_id: String = ""
var _replay_only: bool = false
var _retry_intent: String = ""
var _recovery_banner: HBoxContainer
var _presentation_context: Dictionary = {}
var _definition: NPSPerformanceDefinition
var _resume_cursor: Dictionary = {}
var _terminal_token: String = ""
var _using_fallback: bool = false
var _previous_focus: Control
var checkpoint_persist_error: Error = OK
var _prepare_timer: Timer
var _release_actions: Array[String] = []
var _pause_button: Button
var _pause_overlay: Control
var _stage_process_mode: ProcessMode = Node.PROCESS_MODE_ALWAYS
var _stage_focus: Control
var _pause_text_scale := 0.0

func begin_bound_catalog_presentation(definition: NPSPerformanceDefinition) -> bool:
    if active or definition == null or not definition.validation_error().is_empty():
        return false
    _definition = definition
    var owner := _save_owner()
    _resume_cursor = {}
    if owner != null and definition.resume_at_checkpoints:
        var value: Variant = owner.nps_presentations.get(definition.event_id, {})
        var saved: Dictionary = value if value is Dictionary else {}
        if SaveFileManager._presentation_value_is_safe(saved, 0) \
                and saved.get("edition_id") == definition.edition_id \
                and saved.get("contract_version") is int \
                and saved.get("contract_version") == definition.contract_version \
                and saved.get("checkpoint") is Dictionary \
                and definition.stage_index_for_id(str(saved.get("stage_id", ""))) >= 0:
            _resume_cursor = saved.duplicate(true)
    var accepted := begin_catalog_presentation(definition.event_id, definition.event_id, definition.stages)
    if not accepted:
        _definition = null
        _resume_cursor = {}
    return accepted

func replay_bound_catalog_presentation(definition: NPSPerformanceDefinition, activation_id: String) -> bool:
    if active or definition == null or not definition.validation_error().is_empty():
        return false
    var owner := _save_owner()
    var activation: Variant = owner.nps_activations.get(activation_id, {}) if owner != null else {}
    if owner == null or not activation is Dictionary or str(activation.get("event_id", "")) != definition.event_id:
        return false
    _definition = definition
    _resume_cursor = {}
    var accepted := replay_host_presentation(activation_id, definition.stages)
    if not accepted:
        _definition = null
    return accepted

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    _pause_button = Button.new()
    _pause_button.name = "PresentationPause"
    _pause_button.focus_mode = Control.FOCUS_NONE
    _pause_button.z_index = 4095
    _pause_button.text = "暂停 · Esc"
    _pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
    _pause_button.offset_left = -108
    _pause_button.offset_right = -8
    _pause_button.offset_top = 8
    _pause_button.offset_bottom = 40
    _pause_button.visible = false
    _pause_button.pressed.connect(pause_presentation)
    add_child(_pause_button)

func _process(_delta: float) -> void:
    _update_pause_text_scale()
    if is_instance_valid(_pause_button):
        _pause_button.visible = active and is_instance_valid(current) and current.state == "playing"
        move_child(_pause_button, -1)
    # Stage-local pause buttons use the same modal input ownership.
    if active and is_instance_valid(current) and current.state == "paused" and not is_instance_valid(_pause_overlay):
        pause_presentation()

func _update_pause_text_scale(force := false) -> void:
    var text_scale := clampf(Globals.user_prefs.ui_text_scale if Globals.user_prefs != null else 1.0, 0.9, 1.4)
    if not force and is_equal_approx(_pause_text_scale, text_scale):
        return
    _pause_text_scale = text_scale
    if is_instance_valid(_pause_button):
        _pause_button.add_theme_font_size_override("font_size", roundi(14.0 * text_scale))
        _pause_button.size = Vector2(100, 32) * text_scale
        _pause_button.offset_left = -_pause_button.size.x - 8
        _pause_button.offset_right = -8
        _pause_button.offset_top = 8
        _pause_button.offset_bottom = 8 + _pause_button.size.y
    if is_instance_valid(_pause_overlay):
        var resume_button := _pause_overlay.get_node("ResumePresentation") as Button
        resume_button.add_theme_font_size_override("font_size", roundi(14.0 * text_scale))
        resume_button.size = Vector2(280, 48) * text_scale
        var half_size := resume_button.size * 0.5
        resume_button.offset_left = -half_size.x
        resume_button.offset_right = half_size.x
        resume_button.offset_top = -half_size.y
        resume_button.offset_bottom = half_size.y

func pause_presentation() -> void:
    if not active or not is_instance_valid(current) or current.state not in ["playing", "paused"] or is_instance_valid(_pause_overlay):
        return
    _stage_focus = get_viewport().gui_get_focus_owner()
    current.pause_stage()
    if current.state != "paused":
        return
    _stage_process_mode = current.process_mode
    current.process_mode = Node.PROCESS_MODE_DISABLED
    var shade := ColorRect.new()
    shade.name = "PresentationPauseOverlay"
    shade.z_index = 4096
    shade.color = Color(0, 0, 0, 0.7)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(shade)
    _pause_overlay = shade
    var resume_button := Button.new()
    resume_button.name = "ResumePresentation"
    resume_button.text = "演出已暂停 · 继续（Esc）"
    resume_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    resume_button.position = Vector2(-140, -24)
    resume_button.size = Vector2(280, 48)
    resume_button.pressed.connect(resume_presentation)
    shade.add_child(resume_button)
    _update_pause_text_scale(true)
    resume_button.grab_focus()
    _pause_button.hide()

func resume_presentation() -> void:
    if not is_instance_valid(_pause_overlay):
        return
    _clear_pause_overlay()
    if active and is_instance_valid(current) and current.state == "paused":
        current.process_mode = _stage_process_mode
        current.resume_stage()
        if is_instance_valid(_stage_focus) and current.is_ancestor_of(_stage_focus) and _stage_focus.is_visible_in_tree():
            _stage_focus.grab_focus()
    _stage_focus = null

func _clear_pause_overlay() -> void:
    if is_instance_valid(_pause_overlay):
        remove_child(_pause_overlay)
        _pause_overlay.queue_free()
    _pause_overlay = null

func _input(event: InputEvent) -> void:
    if active and is_instance_valid(current):
        if event.is_action_pressed("ui_cancel") and not event.is_echo():
            if is_instance_valid(_pause_overlay):
                resume_presentation()
            else:
                pause_presentation()
            get_viewport().set_input_as_handled()
            return
        if is_instance_valid(_pause_overlay) and (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventAction):
            if not event.is_echo() and (event.is_action_pressed("ui_accept") or event.is_action_pressed("interact")):
                resume_presentation()
            get_viewport().set_input_as_handled()
            return
    if active or _release_actions.is_empty():
        return
    for action in _release_actions.duplicate():
        if event.is_action_released(action):
            _release_actions.erase(action)
            get_viewport().set_input_as_handled()
        elif event.is_action_pressed(action):
            get_viewport().set_input_as_handled()

func _unhandled_key_input(ev: InputEvent) -> void:
    if not OS.is_debug_build() or active:
        return
    if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_F8:
        var activation := "debug-nps-preview-01"
        if ev.shift_pressed:
            replay_host_presentation(activation, sample_stages)
        else:
            # Stable debug-only event; game-authorized triggers replace F8 later.
            if not begin_host_presentation(activation, "nps_debug_preview",
                    NPSOutcomeLedger.SKIP_AND_RESOLVE,
                    {"inspect_seal": "inspect", "inspect_panel_three": "inspect"},
                    ["inspect_seal"], sample_stages):
                replay_host_presentation(activation, sample_stages)
        get_viewport().set_input_as_handled()

func _save_owner() -> SaveFileManager:
    var node := get_tree().root.get_node_or_null("DataManager")
    if node == null:
        return null
    return node.get_file_data()

func set_presentation_context(context: Dictionary) -> void:
    if active:
        return
    _presentation_context = context.duplicate(true)

func begin_host_presentation(activation_id: String, approved_event: String,
        skip_policy: String, allowed: Dictionary, mandatory: Array,
        approved_scenes: Array[PackedScene], business_plan: Dictionary = {}) -> bool:
    if active:
        return false
    var owner := _save_owner()
    if owner == null:
        return false
    var ledger := NPSOutcomeLedger.new(owner)
    var receipt: Dictionary = ledger.begin_activation(activation_id, approved_event, skip_policy, allowed, mandatory, business_plan)
    if not receipt.get("ok", false):
        return false
    if receipt.get("activation", {}).get("status") != "pending":
        return false
    _ledger = ledger
    _activation_id = activation_id
    _replay_only = false
    if not start_presentation(approved_event, approved_scenes):
        _clear_host()
        return false
    return true

## Trusted authored catalog only; callers cannot send free-form AI reward plans.
func begin_catalog_presentation(activation_id: String, approved_event: String,
        approved_scenes: Array[PackedScene]) -> bool:
    var definition: Dictionary = NPSApprovedEventCatalog.get_definition(approved_event)
    if definition.is_empty():
        return false
    var owner: SaveFileManager = _save_owner()
    if owner == null:
        return false
    for identity in owner.nps_activations:
        if not owner.nps_activations[identity] is Dictionary:
            return false
        if not NPSApprovedEventCatalog.activation_shape_error(owner.nps_activations[identity]).is_empty():
            return false
    # Flush the current Level, Save-group nodes and live player snapshot through
    # the existing DataManager before the NPS ledger writes its first receipt.
    # This keeps Continue routable even if the first authored event is the first
    # thing the player does after New Game.
    var previous_players: Dictionary[int, DataPlayer] = owner.player_data.duplicate(true)
    var previous_world: DataGame = owner.game_data
    var previous_nodes: Dictionary[String, Variant] = owner.nodes_data.duplicate(true)
    var original_player: PlayerEntity = Globals.get_player(1)
    if original_player != null and original_player.has_method("get_data"):
        owner.player_data[1] = original_player.get_data()
    var data_manager: Node = get_tree().root.get_node_or_null("DataManager")
    if data_manager == null or data_manager.call("save_game") != OK:
        owner.player_data = previous_players
        owner.game_data = previous_world
        owner.nodes_data = previous_nodes
        return false
    return begin_host_presentation(activation_id, approved_event,
            str(definition["skip_policy"]), definition["allowed_effects"],
            definition["mandatory"], approved_scenes, definition["business_plan"])

func replay_host_presentation(activation_id: String, approved_scenes: Array[PackedScene]) -> bool:
    if active:
        return false
    var owner := _save_owner()
    if owner == null:
        return false
    var ledger := NPSOutcomeLedger.new(owner)
    var result: Dictionary = ledger.replay_receipt(activation_id)
    if not result.get("ok", false):
        return false
    _ledger = ledger
    _activation_id = activation_id
    _replay_only = true
    if not start_presentation(str(result.get("receipt", {}).get("event_id", "")), approved_scenes):
        _clear_host()
        return false
    return true

func start_presentation(name: String, approved_scenes: Array[PackedScene], stage_media: Array[Resource] = []) -> bool:
    if active or name.is_empty() or approved_scenes.is_empty():
        return false
    if not stage_media.is_empty() and (stage_media.size() != approved_scenes.size() or _ledger != null or _definition != null):
        return false # Bound Host presentations keep their existing definition-owned media.
    for sc in approved_scenes:
        if sc == null:
            return false
    active = true
    event_id = name
    scenes = approved_scenes.duplicate()
    _display_media = stage_media.duplicate()
    stage_index = -1
    if _definition != null and not _resume_cursor.is_empty():
        stage_index = _definition.stage_index_for_id(str(_resume_cursor.get("stage_id", ""))) - 1
    recovery_code = ""
    _retry_intent = ""
    was_paused = get_tree().paused
    _previous_focus = get_viewport().gui_get_focus_owner()
    get_tree().paused = true
    started.emit(event_id)
    _advance()
    return true

func _advance() -> void:
    if not active:
        return
    _dispose()
    stage_index += 1
    if stage_index >= scenes.size():
        _finish("completed")
        return
    _using_fallback = false
    _load_current_stage(false)

func _load_current_stage(use_fallback: bool) -> void:
    if not active or stage_index < 0 or stage_index >= scenes.size():
        return
    _dispose()
    epoch += 1
    var packed: PackedScene = scenes[stage_index]
    if use_fallback and _definition != null:
        packed = _definition.fallback_stages[stage_index]
    var node: Node = packed.instantiate()
    if not node is NPSStage:
        node.free()
        _finish("failed")
        return
    current = node as NPSStage
    current.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(current)
    current.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    current.ready_for_play.connect(_ready_stage)
    current.presentation_finished.connect(_finished_stage)
    current.stage_failed.connect(_failed_stage)
    current.interaction_requested.connect(_checkpoint)
    current.presentation_checkpoint.connect(_on_presentation_checkpoint)
    var context := _presentation_context.duplicate(true)
    context["event_id"] = event_id
    context["token"] = "%s:%d:%d" % [event_id, stage_index, epoch]
    current.token = str(context["token"])
    _terminal_token = ""
    var media: Resource = null
    if _definition != null and not _definition.media.is_empty() and not use_fallback:
        media = _definition.media[stage_index]
    elif _definition == null and not _display_media.is_empty():
        media = _display_media[stage_index]
    if media != null and media.has_method("validation_error"):
        var problem := str(media.call("validation_error"))
        if not problem.is_empty():
            _failed_stage(problem, current.token)
            return
    _prepare_timer = Timer.new()
    _prepare_timer.one_shot = true
    _prepare_timer.wait_time = clampf(_definition.prepare_timeout_seconds if _definition != null else 8.0, 0.05, 60.0)
    _prepare_timer.process_mode = Node.PROCESS_MODE_ALWAYS
    add_child(_prepare_timer)
    _prepare_timer.timeout.connect(_preparation_timed_out.bind(current.token), CONNECT_ONE_SHOT)
    _prepare_timer.start()
    current.prepare(context, media, _resume_cursor.get("checkpoint", {}) if not _resume_cursor.is_empty() else {})

func _valid(token: String) -> bool:
    return active and is_instance_valid(current) and current.token == token and _terminal_token != token

func _preparation_timed_out(token: String) -> void:
    if _valid(token) and current.state not in ["playing", "paused", "completed", "skipped", "aborted"]:
        _failed_stage("prepare_timeout", token)

func _ready_stage(token: String) -> void:
    if _valid(token) and current.state == "ready":
        if is_instance_valid(_prepare_timer):
            _prepare_timer.stop()
        if _definition != null and not _resume_cursor.is_empty() \
                and _resume_cursor.get("stage_id") == _definition.stage_ids[stage_index]:
            current.restore_presentation_checkpoint(_resume_cursor.get("checkpoint", {}))
        _resume_cursor = {}
        current.play_stage()
        _persist_current_presentation()

func _finished_stage(outcome: String, token: String) -> void:
    if not _valid(token):
        return
    _terminal_token = token
    if outcome != "completed":
        _finish(outcome)
    else:
        call_deferred("_advance")

func _failed_stage(reason: String, token: String) -> void:
    if _valid(token):
        _terminal_token = token
        presentation_failed.emit(event_id, reason)
        if _definition != null and not _using_fallback \
                and not _definition.fallback_stages.is_empty() \
                and _definition.fallback_stages[stage_index] != null:
            _using_fallback = true
            call_deferred("_load_current_stage", true)
        else:
            _finish("failed")

func _on_presentation_checkpoint(_snapshot: Dictionary, token: String) -> void:
    if _valid(token):
        _persist_current_presentation()

func _persist_current_presentation() -> bool:
    if _definition == null or _replay_only or _ledger == null or not is_instance_valid(current):
        return true
    var owner := _save_owner()
    if owner == null:
        return false
    var snapshot := {
        "contract_version": _definition.contract_version,
        "edition_id": _definition.edition_id,
        "stage_id": _definition.stage_ids[stage_index],
        "checkpoint": current.capture_presentation_checkpoint()
    }
    if owner.nps_presentations.get(event_id, {}) == snapshot:
        return true
    checkpoint_persist_error = owner.write_presentation_checkpoint(event_id, snapshot)
    if checkpoint_persist_error != OK:
        presentation_pending.emit(event_id, "checkpoint_persist_failed")
    return checkpoint_persist_error == OK

func _checkpoint(checkpoint: String, value: String, token: String) -> void:
    if not _valid(token):
        return
    observed_checkpoint.emit(checkpoint)
    if _ledger == null or _replay_only or _activation_id.is_empty():
        return
    var entry: Dictionary = _ledger.get_activation(_activation_id)
    var effect_type: String = str((entry.get("allowed_effects", {}) as Dictionary).get(checkpoint, ""))
    if effect_type.is_empty():
        checkpoint_receipt.emit(checkpoint, {"ok": false, "code": "not_approved"})
        return
    var receipt: Dictionary = _ledger.commit_checkpoint(_activation_id, checkpoint,
            _activation_id + ":" + checkpoint, effect_type, value)
    checkpoint_receipt.emit(checkpoint, receipt)

func _dispose() -> void:
    _clear_pause_overlay()
    _stage_focus = null
    if is_instance_valid(_prepare_timer):
        _prepare_timer.stop()
        _prepare_timer.queue_free()
    _prepare_timer = null
    if is_instance_valid(current):
        current.cleanup_stage()
        remove_child(current)
        current.queue_free()
    current = null

func _clear_recovery_banner() -> void:
    if is_instance_valid(_recovery_banner):
        remove_child(_recovery_banner)
        _recovery_banner.queue_free()
    _recovery_banner = null

func _show_recovery_banner(reason: String) -> void:
    _clear_recovery_banner()
    var bar := HBoxContainer.new()
    bar.name = "NPSRecoveryBanner"
    bar.process_mode = Node.PROCESS_MODE_ALWAYS
    bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
    bar.offset_bottom = 56
    bar.add_theme_constant_override("separation", 8)
    var label := Label.new()
    label.text = "剧情尚未结算（%s），请检查线索或重试。" % reason
    label.add_theme_font_size_override("font_size", 18)
    label.modulate = Color(1.0, 0.84, 0.4)
    bar.add_child(label)
    var retry := Button.new()
    retry.text = "重试结算"
    retry.pressed.connect(retry_host_resolution)
    bar.add_child(retry)
    var restart := Button.new()
    restart.text = "返回线索"
    restart.pressed.connect(reenter_checkpoint)
    bar.add_child(restart)
    add_child(bar)
    _recovery_banner = bar

func reenter_checkpoint() -> bool:
    if not active or _ledger == null or _replay_only or recovery_code.is_empty():
        return false
    # P2 bounded implementation: reenter the first Stage, where required inspect
    # exists. Future authored EventDefinition will map checkpoint -> exact stage.
    _dispose()
    stage_index = -1
    _advance()
    if is_instance_valid(_recovery_banner):
        move_child(_recovery_banner, get_child_count() - 1)
    return true

func _clear_host() -> void:
    _display_media.clear()
    _ledger = null
    _activation_id = ""
    _replay_only = false
    _retry_intent = ""
    _presentation_context.clear()
    recovery_code = ""

func _is_committed_receipt(result: Dictionary) -> bool:
    if not result.get("ok", false):
        return false
    if str(result.get("code", "")) not in ["committed", "already_committed"]:
        return false
    var receipt: Dictionary = result.get("receipt", {})
    if receipt.get("status") != "committed" or receipt.get("activation_id") != _activation_id:
        return false
    return _ledger != null and _ledger.get_activation(_activation_id).get("status") == "committed"

func _sync_real_player_inventory() -> void:
    # Applied ONLY after durable Host commit. The original PlayerEntity will
    # continue saving the same inventory via get_data(), not overwrite a reward.
    var player: PlayerEntity = Globals.get_player(1)
    var owner: SaveFileManager = _save_owner()
    if player != null and owner != null and player.inventory != null:
        var saved: DataPlayer = owner.player_data.get(1)
        if saved != null:
            player.inventory.items = saved.inventory.duplicate(true)

func _host_resolution_request(intent: String, presentation_outcome: String) -> void:
    if not active or _ledger == null:
        return
    var result: Dictionary = _ledger.resolve_activation(_activation_id, intent)
    host_resolution.emit(result)
    if _is_committed_receipt(result):
        if (result.get("receipt", {}) as Dictionary).has("business_effects"):
            _sync_real_player_inventory()
        _finish_confirmed(presentation_outcome)
        return
    var code: String = str(result.get("code", "host_unknown_error"))
    # "Skip display only" is a lawful non-committing escape from presentation.
    # It MUST never emit a success outcome, and same activation may be resumed.
    if result.get("ok", false) and code == "display_skipped_pending":
        presentation_pending.emit(event_id, code)
        _finish_confirmed("display_skipped_pending")
        return
    recovery_code = code
    _retry_intent = intent
    # Host is still Pending. Keep the activation and the UI/input lock, rather
    # than emitting false "completed". Preserve reliable reentry into inspect.
    _show_recovery_banner(code)
    recovery_required.emit(code, event_id)
    reenter_checkpoint()

func retry_host_resolution() -> void:
    if active and not _retry_intent.is_empty() and _ledger != null and not _replay_only:
        _host_resolution_request(_retry_intent, "completed" if _retry_intent == "complete" else "skipped")

func _finish_confirmed(outcome: String) -> void:
    if not active:
        return
    var id: String = event_id
    # Replay belongs to the current world, not the original event's landing point.
    # Capture this before _clear_host resets the replay flag.
    var return_marker := _definition.return_marker_id if not _replay_only and _definition != null and _definition.return_policy == "marker" else ""
    _dispose()
    _clear_recovery_banner()
    active = false
    event_id = ""
    scenes.clear()
    get_tree().paused = was_paused
    if is_instance_valid(_previous_focus) and _previous_focus.is_inside_tree() and _previous_focus.is_visible_in_tree():
        _previous_focus.call_deferred("grab_focus")
    _previous_focus = null
    _definition = null
    _resume_cursor = {}
    _release_actions.clear()
    for action in ["interact", "character_talk", "ui_accept", "ui_cancel"]:
        if InputMap.has_action(action) and Input.is_action_pressed(action):
            _release_actions.append(action)
    _clear_host()
    if not return_marker.is_empty() and outcome in ["completed", "skipped", "replayed"]:
        return_requested.emit(return_marker)
    ended.emit(id, outcome)

func _finish(outcome: String) -> void:
    if not active:
        return
    if _ledger != null and _replay_only:
        var replay: Dictionary = _ledger.replay_receipt(_activation_id)
        host_resolution.emit(replay)
        var replay_outcome := "replayed" if outcome in ["completed", "skipped"] else outcome
        _finish_confirmed(replay_outcome if replay.get("ok", false) else "replay_failed")
        return
    if _ledger != null and outcome in ["completed", "skipped"]:
        _host_resolution_request("complete" if outcome == "completed" else "skip", outcome)
        return
    # Display-only standalone P1 scenes have no Host activation and no grants.
    _finish_confirmed(outcome)

func skip_all() -> void:
    if is_instance_valid(current):
        current.skip_stage()

func abort_all() -> void:
    if is_instance_valid(current):
        current.abort_stage()
