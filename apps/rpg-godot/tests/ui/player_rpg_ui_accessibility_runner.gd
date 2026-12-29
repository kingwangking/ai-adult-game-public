extends Node
## Focused regression for player help, Host technique feedback, keyboard focus and scaling.

const InkUiTrial = preload("res://scripts/ui/frm_ui_ink_trial.gd")

class FakePlayer extends Node2D:
	var player_id := 1
	var mana := 35.0
	var max_mana := 100.0
	var stamina := 20.0
	var max_stamina := 60.0


class FakeCampaignState extends Node:
	var flags: Dictionary = {}

	func has_flag(flag_id: String) -> bool:
		return bool(flags.get(flag_id, false))


class FakeWorld extends Node:
	var active_character_balloon: Node
	var _family_dialogue_balloon: Node

	func is_dialogue_open() -> bool:
		for balloon: Node in [active_character_balloon, _family_dialogue_balloon]:
			if is_instance_valid(balloon) and balloon.is_inside_tree():
				return true
		return false

	func get_frm_ui_context() -> Dictionary:
		return {"map_id": "frm_map_rural_village", "objective": "沿路前进。"}


var passed := 0
var failures: Array[String] = []
var _ui: CanvasLayer
var _player: FakePlayer
var _world: FakeWorld


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("W4_UI_PASS ", label)
	else:
		failures.append(label)
		push_error("W4_UI_FAIL " + label)


func _run() -> void:
	var frm_hud_layer := CanvasLayer.new()
	frm_hud_layer.name = "FRMWorldHUD"
	frm_hud_layer.layer = 15
	_world = FakeWorld.new()
	_world.add_to_group(Const.GROUP.LEVEL)
	add_child(_world)
	_world.add_child(frm_hud_layer)
	_player = FakePlayer.new()
	_player.add_to_group(Const.GROUP.PLAYER)
	add_child(_player)
	var player_image := Image.create(64, 80, false, Image.FORMAT_RGBA8)
	player_image.fill(Color.WHITE)
	var player_texture := ImageTexture.create_from_image(player_image)
	var player_frames := SpriteFrames.new()
	player_frames.add_animation("idle")
	player_frames.add_frame("idle", player_texture)
	var player_sprite := AnimatedSprite2D.new()
	player_sprite.name = "AnimatedSprite2D"
	player_sprite.sprite_frames = player_frames
	player_sprite.animation = "idle"
	_player.add_child(player_sprite)
	var scene := load("res://scenes/ui/player_rpg_ui.tscn") as PackedScene
	_check("player UI scene loads", scene != null)
	if scene == null:
		_finish()
		return
	_ui = scene.instantiate() as CanvasLayer
	_check("player UI script is attached", _ui.get_script() != null)
	if _ui.get_script() == null:
		_finish()
		return
	_world.add_child(_ui)
	await get_tree().process_frame
	_ui.call("refresh")
	if OS.get_cmdline_user_args().has("--story-source-footer-only"):
		_test_save_status_readability()
		await _test_story_replay_list_layout()
		await _test_story_source_footer()
		_finish()
		return
	_test_ink_paper_native_readability()
	_test_save_status_readability()
	_test_dialogue_hud_visibility()
	await _test_frm_bottom_strip_avoids_player()
	await _test_cancel_from_focused_search()
	await _test_stage_caption_settings()
	await _test_interaction_prompt_bindings()
	_test_pause_controls_follow_remaps()
	await _test_pause_summary_scroll()
	await _test_story_replay_list_layout()

	var controls := _ui.find_child("ControlsHint", true, false) as Label
	var control_copy := str(_ui.call("_controls_summary_copy", true, false))
	_check("control strip explains arrows, A, E and Q without treating W as movement",
		controls != null and control_copy.contains("↑")
		and (control_copy.contains("A 攻击") or control_copy.contains("A攻击"))
		and control_copy.contains("E") and control_copy.contains("互动")
		and (control_copy.contains("Q 角色对话") or control_copy.contains("Q角色对话"))
		and not control_copy.contains("W 上移") and not control_copy.contains("W 移动"))
	_check("player-facing W/R/F guidance requires learning and scene/resource conditions",
		control_copy.contains("W/R/F 需先学会") and control_copy.contains("场景与资源条件")
		and not control_copy.contains("Host") and not control_copy.contains("已解锁功法"))
	var valley_menu := _ui.find_child("ValleyMenuButton", true, false) as Button
	_check("FRM HUD hides the duplicate controls strip and offers its compact menu",
		controls != null and not controls.is_visible_in_tree()
		and valley_menu != null and valley_menu.is_visible_in_tree())
	var full_control_summary := control_copy
	_check("normal control strip keeps concise keyboard hints and discloses controller mappings",
		full_control_summary.contains("手柄：方向键/左摇杆移动")
		and full_control_summary.contains("下方键攻击") and full_control_summary.contains("右肩键行囊"))
	_check("unreadable chapter state never claims a technique is learned",
		str(_ui.find_child("TechniqueStatus_wind_art", true, false).text).contains("章节记录未载入")
		and str(_ui.find_child("TechniqueStatus_luo_yan_step", true, false).text).contains("章节记录未载入")
		and str(_ui.find_child("TechniqueStatus_fireball", true, false).text).contains("章节记录未载入"))

	var campaign := FakeCampaignState.new()
	campaign.name = "FRMCampaignState"
	_world.add_child(campaign)
	_ui.call("_refresh_technique_feedback", _player, DataPlayer.new())
	_check("known chapter records label locked W/R/F distinctly",
		str(_ui.find_child("TechniqueStatus_wind_art", true, false).text).contains("未解锁")
		and str(_ui.find_child("TechniqueStatus_luo_yan_step", true, false).text).contains("未解锁")
		and str(_ui.find_child("TechniqueStatus_fireball", true, false).text).contains("未解锁"))
	campaign.flags["frm_wind_art_unlocked"] = true
	_ui.call("_refresh_technique_feedback", _player, DataPlayer.new())
	_check("technique availability follows only the matching Host unlock flag",
		str(_ui.find_child("TechniqueStatus_wind_art", true, false).text).contains("已学会")
		and str(_ui.find_child("TechniqueStatus_luo_yan_step", true, false).text).contains("未解锁")
		and str(_ui.find_child("TechniqueStatus_fireball", true, false).text).contains("未解锁"))
	_check("resource feedback displays current mana and stamina values",
		str(_ui.find_child("TechniqueResourceStatus", true, false).text) == "灵力 35/100 · 体力 20/60")
	var techniques_binding := _ui.find_child("HelpBinding_techniques", true, false) as Label
	var techniques_row := techniques_binding.get_parent() as HBoxContainer if techniques_binding != null else null
	var techniques_title := techniques_row.get_child(0) as Label if techniques_row != null and techniques_row.get_child_count() > 0 else null
	var typed_player := PlayerEntity.new()
	var saved_player := DataPlayer.new()
	typed_player.mana = 37.0
	saved_player.mana = 91.0
	_check("HUD resource reads prefer live PlayerEntity fields over saved snapshots",
		float(_ui.call("_read_player_resource", typed_player, saved_player, &"mana")) == 37.0)
	_check("HUD resource reads use typed DataPlayer fields when no live player exists",
		float(_ui.call("_read_player_resource", null, saved_player, &"mana")) == 91.0)
	_check("HUD resource reads preserve reflective fallback for lightweight player adapters",
		float(_ui.call("_read_player_resource", _player, saved_player, &"mana")) == 35.0)
	typed_player.free()
	_check("help rows expose current bindings and per-technique Host availability",
		_ui.call("open_page", "help")
		and str(_ui.find_child("HelpBinding_move", true, false).text).contains("↑")
		and str(_ui.find_child("HelpBinding_move", true, false).text).contains("左摇杆")
		and str(_ui.find_child("HelpBinding_move", true, false).text).contains("方向键")
		and str(_ui.find_child("HelpBinding_attack", true, false).text).contains("A")
		and str(_ui.find_child("HelpBinding_attack", true, false).text).contains("手柄下方键")
		and str(_ui.find_child("HelpBinding_interact", true, false).text).contains("E")
		and str(_ui.find_child("HelpBinding_interact", true, false).text).contains("手柄左侧键")
		and str(_ui.find_child("HelpBinding_talk", true, false).text).contains("Q")
		and str(_ui.find_child("HelpBinding_talk", true, false).text).contains("手柄上方键")
		and str(_ui.find_child("HelpBinding_inventory", true, false).text).contains("手柄右肩键")
		and str(_ui.find_child("HelpBinding_techniques", true, false).text).contains("W 御风诀（已学会")
		and str(_ui.find_child("HelpBinding_techniques", true, false).text).contains("R 罗烟步（未解锁")
		and str(_ui.find_child("HelpBinding_techniques", true, false).text).contains("F 火弹（未解锁")
		and str(_ui.find_child("HelpBinding_techniques", true, false).text).contains("耗体力")
		and str(_ui.find_child("HelpBinding_techniques", true, false).text).contains("近身")
		and techniques_title != null and techniques_title.text == "功法状态")
	_ui.call("close_page")

	var quick_help := _ui.find_child("QuickHelpButton", true, false) as Button
	var help_tab := _ui.find_child("Tab_help", true, false) as Button
	var help_page_down := _ui.find_child("HelpPageDownButton", true, false) as Button
	var help_page_up := _ui.find_child("HelpPageUpButton", true, false) as Button
	if quick_help != null:
		quick_help.grab_focus()
	var opened := quick_help != null and quick_help.has_focus() and bool(_ui.call("open_page", "help"))
	_check("opening help transfers keyboard focus into the modal", opened and help_tab != null
		and get_viewport().gui_get_focus_owner() == help_tab and _ui.get("_previous_focus") == quick_help)
	_check("help has focusable page controls reachable from its navigation tab",
		help_tab != null and help_page_down != null and help_page_up != null
		and help_tab.focus_neighbor_right == help_page_down.get_path()
		and help_page_down.focus_neighbor_left == help_page_up.get_path()
		and help_page_up.focus_neighbor_left == help_tab.get_path()
		and help_page_up.focus_neighbor_right == help_page_down.get_path()
		and help_page_down.focus_mode == Control.FOCUS_ALL
		and help_page_up.focus_mode == Control.FOCUS_ALL)
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.physical_keycode = KEY_ESCAPE
	escape.pressed = true
	_check("Escape key event matches the mapped pause action", escape.is_action_pressed("ui_cancel"))
	_ui.call("_unhandled_input", escape)
	await get_tree().process_frame
	var quick_help_was_visible := quick_help != null and quick_help.is_visible_in_tree()
	_check("FRM world HUD hides the quick-action focus target", not quick_help_was_visible)
	var focus_was_restored_or_released := ((quick_help_was_visible and get_viewport().gui_get_focus_owner() == quick_help)
		or (not quick_help_was_visible and get_viewport().gui_get_focus_owner() == null))
	_check("Escape closes the modal and restores visible focus or releases hidden quick-action focus",
		not bool(_ui.get("_modal_open")) and not get_tree().paused and focus_was_restored_or_released)
	_test_controller_ui_dispatch()

	var old_scale := float(_ui.get("_ui_text_scale"))
	var old_contrast := bool(_ui.get("_high_contrast_ui"))
	_ui.call("apply_accessibility_preferences", 1.4, true)
	await _check_resolution(Vector2i(640, 360))
	await _check_resolution(Vector2i(900, 600))
	await _check_resolution(Vector2i(1280, 720))
	await _check_resolution(Vector2i(1920, 1080))
	await _test_growth_scroll_and_agent_copy()
	_ui.call("open_page", "help")
	_ui.call("_layout_modal")
	var move_binding := _ui.find_child("HelpBinding_move", true, false) as Label
	var close_button := _ui.find_child("CloseButton", true, false) as Button
	var focus_style := close_button.get_theme_stylebox("focus") as StyleBoxFlat if close_button != null else null
	var shared_theme := _ui.get("_button_theme") as Theme
	var shared_focus := shared_theme.get_stylebox("focus", "Button") as StyleBoxFlat if shared_theme != null else null
	_check("high contrast keeps the shared button theme unchanged and overrides focus per control",
		shared_focus != null and shared_focus.border_width_left == 2
		and focus_style != null and focus_style != shared_focus and focus_style.border_width_left == 3)
	var base_size := int(move_binding.get_meta("accessibility_base_font_size")) if move_binding != null else 0
	var compact_scale := 0.92 if get_viewport().get_visible_rect().size.y <= 420 else 1.0
	_check("text scaling remains applied to help rows and focus has a visible high-contrast border",
		move_binding != null and move_binding.get_theme_font_size("font_size") == maxi(10, roundi(float(base_size) * 1.4 * compact_scale))
		and focus_style != null and focus_style.border_width_left >= 3)
	_ui.call("close_page")
	_ui.call("apply_accessibility_preferences", old_scale, old_contrast)
	var restored_focus := close_button.get_theme_stylebox("focus") as StyleBoxFlat
	_check("restoring contrast preserves the original button focus border",
		restored_focus != null and restored_focus.border_width_left == (3 if old_contrast else 2))
	_finish()


func _test_ink_paper_native_readability() -> void:
	var enabled := InkUiTrial.enabled()
	var trial_requested := OS.get_environment("FRM_UI_INK_ART_TRIAL") == "1"
	_check("ink UI trial activation follows the explicit runtime flag and verified sidecar", enabled == trial_requested)
	var journal_panel := _ui.find_child("JournalPanel", true, false) as PanelContainer
	var interaction_panel := _ui.find_child("InteractionPanel", true, false) as PanelContainer
	var interaction_hint := _ui.find_child("InteractionHint", true, false) as Label
	var journey_button := _ui.find_child("ValleyMenuButton", true, false) as Button
	var save_button := _ui.find_child("SaveButton", true, false) as Button
	var inventory_tab := _ui.find_child("Tab_inventory", true, false) as Button
	var goal_card := _ui.find_child("QuestCurrentGoalCard", true, false) as PanelContainer
	var inventory_list := _ui.find_child("InventoryList", true, false) as ItemList
	var quest_list := _ui.find_child("QuestRows", true, false) as ItemList
	var inventory_search := _ui.find_child("InventorySearch", true, false) as LineEdit
	var quest_search := _ui.find_child("QuestSearch", true, false) as LineEdit
	var behavior_is_unchanged := (inventory_list != null and quest_list != null
		and inventory_list.select_mode == ItemList.SELECT_SINGLE and quest_list.select_mode == ItemList.SELECT_SINGLE
		and inventory_search != null and quest_search != null
		and inventory_search.text_changed.is_connected(Callable(_ui, "_on_inventory_search_changed"))
		and quest_search.text_changed.is_connected(Callable(_ui, "_on_quest_search_changed"))
		and inventory_list.item_selected.is_connected(Callable(_ui, "_on_inventory_item_selected"))
		and quest_list.item_selected.is_connected(Callable(_ui, "_on_quest_item_selected")))
	_check("ink styling leaves search, filter and single-selection signals connected", behavior_is_unchanged)
	if not enabled:
		_check("ink trial OFF preserves the original interaction strip and journey button",
			interaction_panel != null and interaction_panel.get_theme_stylebox("panel") is StyleBoxFlat
			and journey_button != null and not journey_button.has_theme_stylebox_override("normal"))
		var original_journal_style := journal_panel.get_theme_stylebox("panel") as StyleBoxFlat if journal_panel != null else null
		var original_goal_style := goal_card.get_theme_stylebox("panel") as StyleBoxFlat if goal_card != null else null
		_check("ink trial OFF preserves the dark goal card and native ItemList/LineEdit themes",
			original_goal_style != null and original_goal_style.bg_color == Color("202a29")
			and original_journal_style != null and original_journal_style.bg_color == Color("151b1e")
			and inventory_list != null and quest_list != null
			and not inventory_list.has_theme_stylebox_override("panel")
			and not quest_list.has_theme_stylebox_override("panel")
			and inventory_search != null and quest_search != null
			and not inventory_search.has_theme_stylebox_override("normal")
			and not quest_search.has_theme_stylebox_override("normal")
			and not inventory_search.has_theme_color_override("font_placeholder_color")
			and not quest_search.has_theme_color_override("font_placeholder_color"))
		_check("ink trial OFF keeps the existing journal button theme without trial style overrides",
			save_button != null and save_button.theme == _ui.get("_button_theme")
			and not save_button.has_theme_stylebox_override("normal")
			and inventory_tab != null and inventory_tab.theme == _ui.get("_button_theme")
			and not inventory_tab.has_theme_stylebox_override("normal"))
		return
	var scale := float(_ui.get("_ui_text_scale"))
	var old_high_contrast := bool(_ui.get("_high_contrast_ui"))
	_ui.call("apply_accessibility_preferences", scale, false)
	var journal_paper := journal_panel.get_theme_stylebox("panel") as StyleBoxTexture if journal_panel != null else null
	var button_paper := save_button.get_theme_stylebox("normal") as StyleBoxTexture if save_button != null else null
	var tab_paper := inventory_tab.get_theme_stylebox("normal") as StyleBoxTexture if inventory_tab != null else null
	var goal_paper := goal_card.get_theme_stylebox("panel") as StyleBoxTexture if goal_card != null else null
	var inventory_panel := inventory_list.get_theme_stylebox("panel") as StyleBoxFlat if inventory_list != null else null
	var quest_panel := quest_list.get_theme_stylebox("panel") as StyleBoxFlat if quest_list != null else null
	var inventory_selected := inventory_list.get_theme_stylebox("selected") as StyleBoxFlat if inventory_list != null else null
	var inventory_selected_focus := inventory_list.get_theme_stylebox("selected_focus") as StyleBoxFlat if inventory_list != null else null
	var inventory_focus := inventory_list.get_theme_stylebox("focus") as StyleBoxFlat if inventory_list != null else null
	var inventory_edit := inventory_search.get_theme_stylebox("normal") as StyleBoxFlat if inventory_search != null else null
	var inventory_edit_focus := inventory_search.get_theme_stylebox("focus") as StyleBoxFlat if inventory_search != null else null
	var quest_edit := quest_search.get_theme_stylebox("normal") as StyleBoxFlat if quest_search != null else null
	_check("ink paper card uses the supplied texture with dark ink over warm light ItemList and search surfaces",
		journal_paper != null and journal_paper.texture != null
		and button_paper != null and button_paper.texture != null
		and tab_paper != null and tab_paper.texture != null
		and save_button != null and save_button.get_theme_color("font_color") == InkUiTrial.INK
		and save_button.get_theme_color("font_hover_pressed_color") == InkUiTrial.INK
		and inventory_tab != null and inventory_tab.get_theme_color("font_color") == InkUiTrial.INK
		and goal_paper != null and goal_paper.texture != null
		and inventory_panel != null and inventory_panel.bg_color == Color("f7f2e4")
		and quest_panel != null and quest_panel.bg_color == Color("f7f2e4")
		and inventory_list != null and inventory_list.get_theme_color("font_color") == Color("253a35")
		and inventory_selected != null and inventory_selected.bg_color == Color("d5e0d1")
		and inventory_selected_focus != null and inventory_selected_focus.border_width_left == 2
		and inventory_focus != null and inventory_focus.border_width_left == 2
		and inventory_edit != null and inventory_edit.bg_color == Color("f7f2e4")
		and inventory_edit_focus != null and inventory_edit_focus.border_width_left == 2
		and inventory_search != null and inventory_search.get_theme_color("font_placeholder_color") == Color("617168")
		and inventory_search.get_theme_color("caret_color") == Color("2f7367")
		and inventory_search.get_theme_color("selection_color") == Color("d5e0d1")
		and quest_edit != null and quest_edit.bg_color == Color("f7f2e4")
		and quest_search != null and quest_search.get_theme_color("font_placeholder_color") == Color("617168"))
	_ui.call("apply_accessibility_preferences", scale, true)
	var strip_dark := interaction_panel.get_theme_stylebox("panel") as StyleBoxFlat
	_check("paper interaction strip follows the existing high-contrast setting",
		strip_dark != null and strip_dark.bg_color == Color("151b1e")
		and strip_dark.border_width_left == 3
		and interaction_hint.get_theme_color("font_color") == Color("fffdf3")
		and journey_button.get_theme_stylebox("normal") is StyleBoxFlat
		and journey_button.get_theme_color("font_color") == Color("fffdf3"))
	var high_contrast_panel := journal_panel.get_theme_stylebox("panel") as StyleBoxFlat if journal_panel != null else null
	var high_contrast_button := save_button.get_theme_stylebox("normal") as StyleBoxFlat if save_button != null else null
	var high_contrast_tab := inventory_tab.get_theme_stylebox("normal") as StyleBoxFlat if inventory_tab != null else null
	var high_contrast_button_hover := save_button.get_theme_stylebox("hover") as StyleBoxFlat if save_button != null else null
	var high_contrast_button_pressed := save_button.get_theme_stylebox("pressed") as StyleBoxFlat if save_button != null else null
	var high_contrast_button_focus := save_button.get_theme_stylebox("focus") as StyleBoxFlat if save_button != null else null
	var high_contrast_goal := goal_card.get_theme_stylebox("panel") as StyleBoxFlat if goal_card != null else null
	var high_contrast_quest_panel := quest_list.get_theme_stylebox("panel") as StyleBoxFlat if quest_list != null else null
	var high_contrast_edit := inventory_search.get_theme_stylebox("normal") as StyleBoxFlat if inventory_search != null else null
	var high_contrast_focus := inventory_search.get_theme_stylebox("focus") as StyleBoxFlat if inventory_search != null else null
	_check("high contrast uses a dark journal panel with a strong gold border",
		high_contrast_panel != null and high_contrast_panel.bg_color == Color("151b1e")
		and high_contrast_panel.border_width_left == 3 and high_contrast_panel.border_color == Color("fff0a8"))
	_check("high contrast buttons use dark states, light text and a strong gold focus ring",
		high_contrast_button != null and high_contrast_button.bg_color == Color("202a29")
		and high_contrast_tab != null and high_contrast_tab.bg_color == Color("202a29")
		and high_contrast_button_hover != null and high_contrast_button_hover.bg_color == Color("34423c")
		and high_contrast_button_pressed != null and high_contrast_button_pressed.bg_color == Color("45635a")
		and high_contrast_button_focus != null and high_contrast_button_focus.border_width_left == 3
		and high_contrast_button_focus.border_color == Color("fff0a8")
		and save_button != null and save_button.get_theme_color("font_color") == Color("fffdf3")
		and save_button.get_theme_color("font_hover_pressed_color") == Color("fffdf3")
		and inventory_tab != null and inventory_tab.get_theme_color("font_color") == Color("fffdf3")
		and save_button.get_theme_color("font_hover_color") == Color("fffdf3")
		and save_button.get_theme_color("font_pressed_color") == Color("fffdf3")
		and save_button.get_theme_color("font_disabled_color") == Color("d3d8d0"))
	_check("high contrast keeps card, native list and search readable",
		high_contrast_goal != null and high_contrast_goal.bg_color == Color("151b1e")
		and high_contrast_edit != null and high_contrast_edit.bg_color == Color("202a29")
		and high_contrast_focus != null and high_contrast_focus.border_width_left == 3
		and inventory_search != null and inventory_search.get_theme_color("font_color") == Color("fffdf3")
		and high_contrast_quest_panel != null and high_contrast_quest_panel.bg_color == Color("202a29")
		and quest_list != null and quest_list.get_theme_color("font_color") == Color("fffdf3"))
	_ui.call("apply_accessibility_preferences", scale, false)
	var restored_journal := journal_panel.get_theme_stylebox("panel") as StyleBoxTexture if journal_panel != null else null
	_check("turning high contrast off restores paper interaction guidance and journey button",
		interaction_panel.get_theme_stylebox("panel") is StyleBoxTexture
		and interaction_hint.get_theme_color("font_color") == InkUiTrial.INK
		and journey_button.get_theme_stylebox("normal") is StyleBoxTexture
		and journey_button.get_theme_color("font_color") == InkUiTrial.INK)
	var restored_button := save_button.get_theme_stylebox("normal") as StyleBoxTexture if save_button != null else null
	var restored_tab := inventory_tab.get_theme_stylebox("normal") as StyleBoxTexture if inventory_tab != null else null
	_check("turning high contrast off restores paper journal, buttons and field palette",
		restored_journal != null and restored_journal.texture != null
		and restored_button != null and restored_button.texture != null
		and restored_tab != null and restored_tab.texture != null
		and save_button != null and save_button.get_theme_color("font_color") == InkUiTrial.INK
		and save_button.get_theme_color("font_hover_pressed_color") == InkUiTrial.INK
		and inventory_tab != null and inventory_tab.get_theme_color("font_color") == InkUiTrial.INK
		and inventory_search != null
		and inventory_search.get_theme_color("font_color") == Color("253a35")
		and inventory_search.get_theme_stylebox("normal") is StyleBoxFlat
		and (inventory_search.get_theme_stylebox("normal") as StyleBoxFlat).bg_color == Color("f7f2e4"))
	_ui.call("apply_accessibility_preferences", scale, old_high_contrast)


func _test_save_status_readability() -> void:
	var status := _ui.find_child("StatusMessage", true, false) as Label
	var old_scale := float(_ui.get("_ui_text_scale"))
	var old_contrast := bool(_ui.get("_high_contrast_ui"))
	var ink_enabled := InkUiTrial.enabled()
	var journal_panel := _ui.find_child("JournalPanel", true, false) as PanelContainer
	_ui.call("apply_accessibility_preferences", old_scale, false)
	_ui.call("_set_save_status_message", OK)
	_check("save success copy uses ink on the normal paper surface, or the existing light native text",
		status != null
		and status.text == "进度已保存。"
		and status.get_theme_color("font_color") == (InkUiTrial.INK if ink_enabled else Color(0.82, 0.9, 0.8))
		and journal_panel != null
		and (journal_panel.get_theme_stylebox("panel") is StyleBoxTexture) == ink_enabled)
	_ui.call("_set_save_status_message", ERR_FILE_CANT_WRITE)
	_check("save failure copy uses a readable matching normal-surface color",
		status != null
		and status.text.contains("保存失败")
		and status.get_theme_color("font_color") == (Color("8f3029") if ink_enabled else Color(1.0, 0.56, 0.48)))
	_ui.call("apply_accessibility_preferences", old_scale, true)
	_ui.call("_set_save_status_message", OK)
	_check("high-contrast save success copy remains light on the dark journal",
		status != null and status.text == "进度已保存。"
		and status.get_theme_color("font_color") == Color("fffdf3")
		and journal_panel != null
		and journal_panel.get_theme_stylebox("panel") is StyleBoxFlat
		and (journal_panel.get_theme_stylebox("panel") as StyleBoxFlat).bg_color == Color("151b1e"))
	_ui.call("_set_save_status_message", ERR_FILE_CANT_WRITE)
	_check("high-contrast save failure copy remains visible on the dark journal",
		status != null and status.text.contains("保存失败")
		and status.get_theme_color("font_color") == Color("ffb8ab"))
	_ui.call("apply_accessibility_preferences", old_scale, old_contrast)
	_ui.call("_set_save_status_message", OK)


func _test_growth_scroll_and_agent_copy() -> void:
	var viewport := get_viewport()
	var previous_size: Vector2i = viewport.size
	for size: Vector2i in [Vector2i(640, 360), Vector2i(1024, 576)]:
		viewport.size = size
		await get_tree().process_frame
		await get_tree().process_frame
		_ui.call("_layout_modal")
		_check("growth page opens at %dx%d" % [size.x, size.y], bool(_ui.call("open_page", "growth")))
		await get_tree().process_frame
		await get_tree().process_frame
		var scroll := _ui.find_child("GrowthScroll", true, false) as ScrollContainer
		var content := _ui.find_child("GrowthContent", true, false) as VBoxContainer
		var cultivation := _ui.find_child("CultivationStageSummary", true, false) as Label
		var summary := _ui.find_child("GrowthSummary", true, false) as Label
		var technique := _ui.find_child("TechniqueSummary", true, false) as Label
		var page_container := _ui.find_child("PageContainer", true, false) as Control
		var body := _ui.find_child("JournalBody", true, false) as Control
		var footer := _ui.find_child("Footer", true, false) as Control
		var save_button := _ui.find_child("SaveButton", true, false) as Button
		var resume_button := _ui.find_child("ResumeButton", true, false) as Button
		var structurally_scrolled := (scroll != null and content != null
			and scroll.get_parent() != null and scroll.get_parent().name == "人物状态"
			and content.get_parent() == scroll
			and cultivation != null and cultivation.get_parent() == content
			and summary != null and summary.get_parent() == content
			and technique != null and technique.get_parent() == content
			and scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED
			and (scroll.size_flags_vertical & Control.SIZE_EXPAND) != 0)
		_check("growth details share a vertical-only scroll body at %dx%d" % [size.x, size.y], structurally_scrolled)
		if not structurally_scrolled:
			_ui.call("close_page")
			continue
		cultivation.text = "修炼进度与人物经历。\n".repeat(22)
		summary.text = "人物状态、装备与成长记录。\n".repeat(24)
		technique.text = "功法状态与使用条件。\n".repeat(18)
		await get_tree().process_frame
		await get_tree().process_frame
		var scroll_bar := scroll.get_v_scroll_bar() if scroll != null else null
		var scroll_range := scroll_bar != null and scroll_bar.max_value > scroll_bar.page + 1.0
		if scroll != null and scroll_range:
			scroll.scroll_vertical = 120
			await get_tree().process_frame
		var scroll_works := scroll_range and scroll.scroll_vertical > 0
		var scroll_rect := scroll.get_global_rect() if scroll != null else Rect2()
		var body_rect := body.get_global_rect() if body != null else Rect2()
		var page_rect := page_container.get_global_rect() if page_container != null else Rect2()
		var footer_rect := footer.get_global_rect() if footer != null else Rect2()
		var save_rect := save_button.get_global_rect() if save_button != null else Rect2()
		var resume_rect := resume_button.get_global_rect() if resume_button != null else Rect2()
		var footer_stays_visible := (body != null and footer != null and save_button != null and resume_button != null
			and body_rect.end.y <= footer_rect.position.y + 1.0
			and page_rect.position.y >= body_rect.position.y - 1.0
			and scroll_rect.end.y <= footer_rect.position.y + 1.0
			and save_rect.end.y <= float(size.y) + 1.0 and resume_rect.end.y <= float(size.y) + 1.0)
		_check("long growth content scrolls without covering fixed save/continue footer at %dx%d" % [size.x, size.y], scroll_works and footer_stays_visible)
		_ui.call("close_page")
		await get_tree().process_frame
	viewport.size = previous_size
	await get_tree().process_frame
	await get_tree().process_frame
	_ui.call("_layout_modal")
	_ui.call("set_agent_context_available", true, 78)
	var agent_status := _ui.find_child("LocalAgentStatus", true, false) as Label
	var agent_opt_in := _ui.find_child("LocalAgentOptIn", true, false) as CheckButton
	_check("Agent context uses player-facing copy without exposing chapter IDs or opting in", agent_status != null and agent_opt_in != null
		and agent_status.text == "可与眼前角色交谈；是否启用由你决定。"
		and not agent_status.text.contains("CH") and not agent_opt_in.button_pressed)
	_check("qualified Agent page remains reachable but requires explicit opt-in", bool(_ui.call("open_page", "agent"))
		and agent_opt_in != null and not agent_opt_in.button_pressed)
	_ui.call("set_agent_context_available", false)
	_check("leaving NPC context keeps Agent unavailable and restores proximity guidance",
		not bool(_ui.call("get", "_agent_context_available"))
		and agent_status != null and agent_status.text == "请靠近当前可交谈的角色。"
		and agent_opt_in != null and agent_opt_in.disabled)


func _test_stage_caption_settings() -> void:
	var previous_viewport_size: Vector2i = get_viewport().size
	get_viewport().size = Vector2i(640, 360)
	await get_tree().process_frame
	await get_tree().process_frame
	var stage_scene := load("res://scenes/nps/frm_wind_art_training.tscn") as PackedScene
	var stage := stage_scene.instantiate() as NPSStage if stage_scene != null else null
	_check("NPS Stage scene loads for live accessibility settings", stage != null)
	if stage == null:
		get_viewport().size = previous_viewport_size
		return
	_world.add_child(stage)
	await get_tree().process_frame
	var caption := stage.find_child("Story", true, false) as Label
	var world_scene := load("res://scenes/levels/frm_han_village.tscn") as PackedScene
	var world_level := world_scene.instantiate() as FRMWorldLevel if world_scene != null else null
	_check("real FRM World scene loads for Node2D Settings dispatch", world_level != null)
	if world_level == null:
		stage.queue_free()
		get_viewport().size = previous_viewport_size
		return
	# Keep this focused accessibility fixture independent of the runner's fake player.
	var world_player := world_level.get_node_or_null("Entities/P1")
	if world_player != null:
		world_level.get_node("Entities").remove_child(world_player)
		world_player.free()
	var restore_fake_player_group := _player.is_in_group(Const.GROUP.PLAYER)
	if restore_fake_player_group:
		_player.remove_from_group(Const.GROUP.PLAYER)
	add_child(world_level)
	await get_tree().process_frame
	_test_technique_failure_copy(world_level)
	var settings_scene := load("res://scenes/menus/settings_menu.tscn") as PackedScene
	var settings := settings_scene.instantiate() as SettingsMenu if settings_scene != null else null
	_check("settings menu scene loads beside an active Stage and FRM World", settings != null and caption != null)
	if settings == null or caption == null:
		stage.queue_free()
		world_level.queue_free()
		await get_tree().process_frame
		get_viewport().size = previous_viewport_size
		if restore_fake_player_group and not _player.is_in_group(Const.GROUP.PLAYER):
			_player.add_to_group(Const.GROUP.PLAYER)
		return
	add_child(settings)
	await get_tree().process_frame
	var frm_hud := _world.get_node_or_null("FRMWorldHUD") as CanvasLayer
	_check("settings menu CanvasLayer renders above the FRM world HUD",
		frm_hud != null and settings.layer > frm_hud.layer)
	var prefs: UserPrefs = Globals.user_prefs
	var old_scale := prefs.ui_text_scale if prefs != null else 1.0
	var old_contrast := prefs.high_contrast_ui if prefs != null else false
	var settings_panel := settings.get_node_or_null("Panel/BackgroundPanel") as Panel
	var settings_heading := settings.find_child("Heading", true, false) as Label
	var settings_close := settings.find_child("CloseButton", true, false) as Button
	var settings_language := settings.find_child("LanguageDropdown", true, false) as Button
	var settings_contrast_toggle := settings.find_child("HighContrastToggle", true, false) as Button
	settings.call("_on_high_contrast_toggled", false)
	var ink_enabled := InkUiTrial.enabled()
	var initial_panel_style := settings_panel.get_theme_stylebox("panel") if settings_panel != null else null
	var initial_button_style := settings_close.get_theme_stylebox("normal") if settings_close != null else null
	var initial_language_style := settings_language.get_theme_stylebox("normal") if settings_language != null else null
	var initial_toggle_style := settings_contrast_toggle.get_theme_stylebox("normal") if settings_contrast_toggle != null else null
	_check("settings consumes private paper panel, button skins and ink text when the trial is enabled",
		(initial_panel_style is StyleBoxTexture and initial_button_style is StyleBoxTexture
			and initial_language_style is StyleBoxTexture and initial_toggle_style is StyleBoxTexture
			and settings_heading != null and settings_heading.get_theme_color("font_color") == InkUiTrial.INK)
		if ink_enabled else (not initial_panel_style is StyleBoxTexture
			and settings_close != null and not settings_close.has_theme_stylebox_override("normal")
			and settings_language != null and not settings_language.has_theme_stylebox_override("normal")
			and settings_contrast_toggle != null and not settings_contrast_toggle.has_theme_stylebox_override("normal")))
	settings.call("_on_high_contrast_toggled", true)
	var contrast_panel_style := settings_panel.get_theme_stylebox("panel") if settings_panel != null else null
	var contrast_button_style := settings_close.get_theme_stylebox("normal") if settings_close != null else null
	var contrast_language_style := settings_language.get_theme_stylebox("normal") if settings_language != null else null
	var contrast_toggle_style := settings_contrast_toggle.get_theme_stylebox("normal") if settings_contrast_toggle != null else null
	_check("settings high contrast uses dark native panel and button styles with light text",
		(contrast_panel_style is StyleBoxFlat and contrast_panel_style.bg_color == Color("202a29")
			and contrast_button_style is StyleBoxFlat and contrast_button_style.bg_color == Color("202a29")
			and contrast_language_style is StyleBoxFlat and contrast_language_style.bg_color == Color("202a29")
			and contrast_toggle_style is StyleBoxFlat and contrast_toggle_style.bg_color == Color("202a29")
			and settings_heading != null and settings_heading.get_theme_color("font_color") == Color("fffdf3"))
		if ink_enabled else (not settings_close.has_theme_stylebox_override("normal")
			and not settings_language.has_theme_stylebox_override("normal")
			and not settings_contrast_toggle.has_theme_stylebox_override("normal")))
	settings.call("_on_high_contrast_toggled", false)
	var restored_panel_style := settings_panel.get_theme_stylebox("panel") if settings_panel != null else null
	var restored_button_style := settings_close.get_theme_stylebox("normal") if settings_close != null else null
	var restored_language_style := settings_language.get_theme_stylebox("normal") if settings_language != null else null
	var restored_toggle_style := settings_contrast_toggle.get_theme_stylebox("normal") if settings_contrast_toggle != null else null
	_check("settings restores paper treatment after high contrast is turned off",
		(restored_panel_style is StyleBoxTexture and restored_button_style is StyleBoxTexture
			and restored_language_style is StyleBoxTexture and restored_toggle_style is StyleBoxTexture)
		if ink_enabled else (not restored_panel_style is StyleBoxTexture
			and not settings_close.has_theme_stylebox_override("normal")
			and not settings_language.has_theme_stylebox_override("normal")
			and not settings_contrast_toggle.has_theme_stylebox_override("normal")))
	settings.call("_on_text_scale_value_changed", 1.4)
	settings.call("_on_high_contrast_toggled", true)
	var expected_caption_size := roundi(float(caption.get_meta("nps_caption_base_font_size")) * 1.4)
	_check("live settings route large text and contrast to an open NPS subtitle",
		caption.get_theme_font_size("font_size") == expected_caption_size
		and caption.get_theme_color("font_color") == Color.WHITE
		and caption.get_theme_constant("outline_size") == 2)
	var world_button := world_level.find_child("FRMTechniqueActionsToggle", true, false) as Button
	var world_prompt_panel := world_level.prompt_label.get_parent() as PanelContainer if world_level.prompt_label != null else null
	var world_objective := world_level.objective_label
	var world_base_scale := float(old_scale)
	var world_button_base_size := int(world_button.get_meta("accessibility_base_font_size", 0)) if world_button != null else 0
	var world_objective_base_size := int(world_objective.get_meta("accessibility_base_font_size", 0)) if world_objective != null else 0
	_check("FRM World Node2D participates in the existing Settings UI group", world_level.is_in_group("player_rpg_ui"))
	_check("Settings group dispatch scales real World controls at 140 percent",
		world_button != null and world_objective != null
		and world_button_base_size > 0 and world_objective_base_size > 0
		and world_button.get_theme_font_size("font_size") == roundi(float(world_button_base_size) * 1.4)
		and world_objective.get_theme_font_size("font_size") == roundi(float(world_objective_base_size) * 1.4))
	var world_button_normal := world_button.get_theme_stylebox("normal") as StyleBoxFlat if world_button != null else null
	var world_button_hover := world_button.get_theme_stylebox("hover") as StyleBoxFlat if world_button != null else null
	var world_button_pressed := world_button.get_theme_stylebox("pressed") as StyleBoxFlat if world_button != null else null
	var world_button_disabled := world_button.get_theme_stylebox("disabled") as StyleBoxFlat if world_button != null else null
	var world_button_focus := world_button.get_theme_stylebox("focus") as StyleBoxFlat if world_button != null else null
	_check("World high contrast button states and focus remain readable",
		world_button_normal != null and world_button_normal.bg_color == Color("101b17")
		and world_button_hover != null and world_button_hover.bg_color == Color("294338")
		and world_button_pressed != null and world_button_pressed.bg_color == Color("354f43")
		and world_button_disabled != null and world_button_disabled.bg_color == Color("101b17")
		and world_button_focus != null and not world_button_focus.draw_center
		and world_button_focus.border_width_left == 3 and world_button_focus.border_color == Color("fff0a8")
		and world_button.get_theme_color("font_color") == Color("fffdf3")
		and world_button.get_theme_color("font_hover_color") == Color("fffdf3")
		and world_button.get_theme_color("font_pressed_color") == Color("fffdf3")
		and world_button.get_theme_color("font_hover_pressed_color") == Color("fffdf3")
		and world_button.get_theme_color("font_disabled_color") == Color("b9b9b9")
		and world_prompt_panel != null and world_prompt_panel.get_theme_stylebox("panel") is StyleBoxFlat
		and (world_prompt_panel.get_theme_stylebox("panel") as StyleBoxFlat).bg_color == Color("101b17"))
	var world_normal_style: StyleBox = world_button.get_meta("accessibility_base_style_normal") if world_button != null else null
	var world_hover_style: StyleBox = world_button.get_meta("accessibility_base_style_hover") if world_button != null else null
	var world_pressed_style: StyleBox = world_button.get_meta("accessibility_base_style_pressed") if world_button != null else null
	var world_disabled_style: StyleBox = world_button.get_meta("accessibility_base_style_disabled") if world_button != null else null
	var world_focus_style: StyleBox = world_button.get_meta("accessibility_base_style_focus") if world_button != null else null
	var world_button_base_font_colors: Dictionary = {}
	if world_button != null:
		for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
			world_button_base_font_colors[color_name] = world_button.get_meta("accessibility_base_" + color_name)
	settings.call("_on_high_contrast_toggled", false)
	var world_button_colors_restored := world_button != null
	if world_button != null:
		for color_name in world_button_base_font_colors:
			world_button_colors_restored = world_button_colors_restored \
				and world_button.get_theme_color(str(color_name)) == world_button_base_font_colors[color_name]
	_check("turning World high contrast off restores original UI14/native button states and text",
		world_button != null
		and world_button.get_theme_stylebox("normal") == world_normal_style
		and world_button.get_theme_stylebox("hover") == world_hover_style
		and world_button.get_theme_stylebox("pressed") == world_pressed_style
		and world_button.get_theme_stylebox("disabled") == world_disabled_style
		and world_button.get_theme_stylebox("focus") == world_focus_style
		and world_button_colors_restored
		and world_button.get_theme_font_size("font_size") == roundi(float(world_button_base_size) * 1.4))
	settings.call("_on_text_scale_value_changed", world_base_scale)
	_check("World font size returns to the stored preference after Settings restoration",
		world_button != null and world_objective != null
		and world_button.get_theme_font_size("font_size") == roundi(float(world_button_base_size) * world_base_scale)
		and world_objective.get_theme_font_size("font_size") == roundi(float(world_objective_base_size) * world_base_scale))
	settings.call("_on_text_scale_value_changed", old_scale)
	settings.call("_on_high_contrast_toggled", old_contrast)
	settings.queue_free()
	stage.queue_free()
	await get_tree().process_frame
	await _test_practice_help_rows(world_level)
	world_level.queue_free()
	await get_tree().process_frame
	await _test_practice_loadout_accessibility()
	get_viewport().size = previous_viewport_size
	await get_tree().process_frame
	if restore_fake_player_group and not _player.is_in_group(Const.GROUP.PLAYER):
		_player.add_to_group(Const.GROUP.PLAYER)


func _test_technique_failure_copy(world_level: FRMWorldLevel) -> void:
	var range_copy := str(world_level.call("_technique_failure_copy", {"code": "out_of_range"}))
	var facing_copy := str(world_level.call("_technique_failure_copy", {"code": "invalid_facing"}))
	_check("fireball range and facing refusals give actionable guidance without claiming a mana charge",
		range_copy.contains("靠近并面向对手") and range_copy.contains("本次未消耗灵力")
		and facing_copy.contains("靠近并面向对手") and facing_copy.contains("本次未消耗灵力")
		and not range_copy.contains("御风诀") and not facing_copy.contains("御风诀"))
	var busy_copy := str(world_level.call("_technique_failure_copy", {"code": "player_busy"}))
	var step_copy := str(world_level.call("_technique_failure_copy", {"code": "step_in_progress"}))
	_check("busy and step refusals say to wait and confirm no resource was spent",
		busy_copy.contains("动作尚未结束") and busy_copy.contains("稍候再试") and busy_copy.contains("资源未消耗")
		and step_copy.contains("动作尚未结束") and step_copy.contains("稍候再试") and step_copy.contains("资源未消耗"))
	var mana_copy := str(world_level.call("_technique_failure_copy", {"code": "insufficient_mana"}))
	_check("low-mana feedback stays technique-generic rather than misnaming Wind Art",
		mana_copy.contains("灵力不足") and mana_copy.contains("本次术法未施放") and not mana_copy.contains("御风诀"))
	var unknown_copy := str(world_level.call("_technique_failure_copy", {"code": "unmapped_adapter_failure"}))
	_check("unmapped failure retains the generic no-state-change fallback",
		unknown_copy.contains("术法未能启动") and unknown_copy.contains("当前资源和位置保持不变"))


func _test_practice_help_rows(world_level: FRMWorldLevel) -> void:
	var previous_ui_scale := float(_ui.get("_ui_text_scale"))
	var previous_ui_contrast := bool(_ui.get("_high_contrast_ui"))
	var restore_fake_world_group := _world.is_in_group(Const.GROUP.LEVEL)
	var restore_world_level_group := world_level.is_in_group(Const.GROUP.LEVEL)
	var prior_world_map_id := world_level.map_id
	var prior_basic_flag_present := world_level.campaign.flags.has("frm_basic_dummy_practice")
	var prior_basic_flag_value: Variant = world_level.campaign.flags.get("frm_basic_dummy_practice", null)
	var prior_wind_flag_present := world_level.campaign.flags.has("frm_wind_art_training_completed")
	var prior_wind_flag_value: Variant = world_level.campaign.flags.get("frm_wind_art_training_completed", null)
	var prior_world_layer := world_level.campaign.changchun_gong_layer
	world_level.map_id = "frm_map_shenshou_valley"
	world_level.campaign.flags["frm_basic_dummy_practice"] = true
	world_level.campaign.flags["frm_wind_art_training_completed"] = false
	world_level.campaign.changchun_gong_layer = 0
	if restore_fake_world_group:
		_world.remove_from_group(Const.GROUP.LEVEL)
	if not restore_world_level_group:
		world_level.add_to_group(Const.GROUP.LEVEL)
	_ui.call("apply_accessibility_preferences", 1.4, false)
	await get_tree().process_frame
	var help_page_opened := bool(_ui.call("open_page", "help"))
	_ui.call("_layout_modal")
	await get_tree().process_frame
	await get_tree().process_frame
	var help_scroll := _ui.find_child("HelpScroll", true, false) as ScrollContainer
	var help_rows: Dictionary = _ui.get("_help_binding_labels")
	var basic_practice_help := help_rows.get("practice_basic") as Label
	var advanced_practice_help := help_rows.get("practice_advanced") as Label
	var basic_practice_row := basic_practice_help.get_parent() as Control if basic_practice_help != null else null
	var advanced_practice_row := advanced_practice_help.get_parent() as Control if advanced_practice_help != null else null
	var help_scroll_has_range := help_scroll != null and help_scroll.get_v_scroll_bar() != null \
		and help_scroll.get_v_scroll_bar().max_value > help_scroll.get_v_scroll_bar().page
	if help_scroll_has_range:
		help_scroll.scroll_vertical = help_scroll.get_v_scroll_bar().max_value
		await get_tree().process_frame
		await get_tree().process_frame
	var help_scroll_rect := help_scroll.get_global_rect() if help_scroll != null else Rect2()
	var basic_help_rect := basic_practice_row.get_global_rect() if basic_practice_row != null else Rect2()
	print("W4_HELP_SCROLL_GEOMETRY viewport=%.1f height=%.1f range=%s bottom_row=%s" % [
		get_viewport().get_visible_rect().size.y,
		help_scroll.size.y if help_scroll != null else 0.0,
		str(help_scroll_has_range), str(help_scroll_rect.intersects(basic_help_rect))
	])
	_check("HelpScroll keeps at least 110 logical pixels for readable rows at 640x360 and UI14",
		help_page_opened and help_scroll != null
		and is_equal_approx(get_viewport().get_visible_rect().size.y, 360.0)
		and help_scroll.size.y >= 110.0)
	_check("HelpScroll shows unlocked basic advice and keeps advanced advice hidden before its gate",
		help_page_opened and basic_practice_row != null and basic_practice_row.visible
		and basic_practice_help.text.contains("面向近处目标")
		and basic_practice_help.text.contains("双人先后任选")
		and advanced_practice_row != null and not advanced_practice_row.visible
		and advanced_practice_help.text.contains("方向键 + R")
		and advanced_practice_help.text.contains("F 火弹反击为选练")
		and help_scroll_has_range and help_scroll_rect.size.y > 0.0
		and help_scroll_rect.intersects(basic_help_rect))
	_ui.call("close_page")
	_ui.call("apply_accessibility_preferences", previous_ui_scale, previous_ui_contrast)
	world_level.map_id = prior_world_map_id
	if prior_basic_flag_present:
		world_level.campaign.flags["frm_basic_dummy_practice"] = prior_basic_flag_value
	else:
		world_level.campaign.flags.erase("frm_basic_dummy_practice")
	if prior_wind_flag_present:
		world_level.campaign.flags["frm_wind_art_training_completed"] = prior_wind_flag_value
	else:
		world_level.campaign.flags.erase("frm_wind_art_training_completed")
	world_level.campaign.changchun_gong_layer = prior_world_layer
	if not restore_world_level_group and world_level.is_in_group(Const.GROUP.LEVEL):
		world_level.remove_from_group(Const.GROUP.LEVEL)
	if restore_fake_world_group and not _world.is_in_group(Const.GROUP.LEVEL):
		_world.add_to_group(Const.GROUP.LEVEL)
	await get_tree().process_frame


func _test_practice_loadout_accessibility() -> void:
	var previous_viewport_size: Vector2i = get_viewport().size
	get_viewport().size = Vector2i(640, 360)
	await get_tree().process_frame
	await get_tree().process_frame
	# Globals.get_player(1) returns the first node in the player group. Keep this
	# scenario bound to the real valley PlayerEntity, not the runner's fake.
	var restore_fake_player_group := _player.is_in_group(Const.GROUP.PLAYER)
	if restore_fake_player_group:
		_player.remove_from_group(Const.GROUP.PLAYER)
	var valley_scene := load("res://scenes/levels/frm_shenshou_valley.tscn") as PackedScene
	var world_level := valley_scene.instantiate() as FRMWorldLevel if valley_scene != null else null
	_check("real Shenshou Valley scene loads for practice accessibility", world_level != null)
	if world_level == null:
		get_viewport().size = previous_viewport_size
		if restore_fake_player_group and not _player.is_in_group(Const.GROUP.PLAYER):
			_player.add_to_group(Const.GROUP.PLAYER)
		return
	add_child(world_level)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var player := Globals.get_player(1) as PlayerEntity
	var panel := world_level.get("_practice_loadout_panel") as PanelContainer
	var mode_buttons: Dictionary = world_level.get("_practice_mode_buttons")
	var start_button := world_level.get("_practice_start_button") as Button
	var settings_button := world_level.get("_practice_settings_button") as Button
	var status := world_level.get("_practice_loadout_status_label") as Label
	var loadout_row := world_level.get("_practice_loadout_options_row") as HBoxContainer
	var loadout_buttons: Dictionary = world_level.get("_practice_loadout_buttons")
	_check("valley practice fixture has its real player and named controls",
		player != null and panel != null and mode_buttons.size() == 2 and start_button != null
		and settings_button != null and status != null and loadout_row != null and loadout_buttons.size() == 3)
	if player == null or panel == null or status == null or settings_button == null:
		world_level.queue_free()
		await get_tree().process_frame
		get_viewport().size = previous_viewport_size
		if restore_fake_player_group and not _player.is_in_group(Const.GROUP.PLAYER):
			_player.add_to_group(Const.GROUP.PLAYER)
		return
	var practice_target: Dictionary = world_level.call("_target_by_id", "g08_optional_practice")
	var target_ready := not practice_target.is_empty() and practice_target.get("position") is Vector2
	_check("valley fixture resolves the authored optional-practice location", target_ready)
	if target_ready:
		player.global_position = world_level.to_global(practice_target["position"])
	var campaign := world_level.campaign as FRMCampaignState
	var practice_unlocked := campaign != null and campaign.set_flag("frm_basic_dummy_practice")
	_check("valley fixture enables only the existing starter-practice gate", practice_unlocked)
	world_level.call("_refresh_practice_loadout_hud", player)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("collapsed practice card is available to the nearby live player",
		practice_unlocked and target_ready and panel.visible and panel.is_visible_in_tree()
		and Globals.get_player(1) == player and not get_tree().paused)
	if not practice_unlocked or not target_ready or not panel.is_visible_in_tree():
		world_level.queue_free()
		await get_tree().process_frame
		get_viewport().size = previous_viewport_size
		if restore_fake_player_group and not _player.is_in_group(Const.GROUP.PLAYER):
			_player.add_to_group(Const.GROUP.PLAYER)
		return
	for high_contrast: bool in [false, true]:
		world_level.set("_practice_selected_mode", "starter")
		world_level.set("_practice_settings_expanded", false)
		world_level.call("_refresh_practice_loadout_hud", player)
		world_level.apply_accessibility_preferences(1.4, high_contrast)
		await get_tree().process_frame
		await get_tree().process_frame
		_check_practice_loadout_layout(world_level, false, high_contrast, InkUiTrial.enabled())
		# Set the later-game mode only to expose its existing configuration row;
		# no practice action, loadout mutation, save or Host outcome is performed.
		world_level.set("_practice_selected_mode", "advanced")
		world_level.call("_refresh_practice_loadout_hud", player)
		settings_button.emit_signal("pressed")
		await get_tree().process_frame
		await get_tree().process_frame
		status.text = "进阶：双人各 18 生命，需侧闪反击；练习偏好：火弹省灵。E / 手柄左侧键 / 左摇杆按下 开始/重开；结束恢复进场资源，无主线奖励。"
		await get_tree().process_frame
		await get_tree().process_frame
		_check("real PracticeSettings press expands the complete advanced card",
			bool(world_level.get("_practice_settings_expanded"))
			and mode_buttons["starter"].is_visible_in_tree()
			and mode_buttons["advanced"].is_visible_in_tree()
			and status.is_visible_in_tree() and loadout_row.is_visible_in_tree())
		_check_practice_loadout_layout(world_level, true, high_contrast, InkUiTrial.enabled())
		settings_button.emit_signal("pressed")
		await get_tree().process_frame
		await get_tree().process_frame
		_check("PracticeSettings press returns the real card to collapsed state",
			not bool(world_level.get("_practice_settings_expanded"))
			and settings_button.is_visible_in_tree()
			and (world_level.get("_practice_start_button") as Button).is_visible_in_tree()
			and not mode_buttons["starter"].is_visible_in_tree()
			and not mode_buttons["advanced"].is_visible_in_tree()
			and not status.is_visible_in_tree() and not loadout_row.is_visible_in_tree())
		_check_practice_loadout_layout(world_level, false, high_contrast, InkUiTrial.enabled())
	world_level.queue_free()
	await get_tree().process_frame
	get_viewport().size = previous_viewport_size
	if restore_fake_player_group and not _player.is_in_group(Const.GROUP.PLAYER):
		_player.add_to_group(Const.GROUP.PLAYER)


func _check_practice_loadout_layout(world_level: FRMWorldLevel, expanded: bool, high_contrast: bool, ink_enabled: bool) -> void:
	var panel := world_level.get("_practice_loadout_panel") as PanelContainer
	var status := world_level.get("_practice_loadout_status_label") as Label
	var mode_buttons: Dictionary = world_level.get("_practice_mode_buttons")
	var loadout_buttons: Dictionary = world_level.get("_practice_loadout_buttons")
	var starter_mode_button := mode_buttons.get("starter") as Button
	var advanced_mode_button := mode_buttons.get("advanced") as Button
	var start_practice_button := world_level.get("_practice_start_button") as Button
	var settings_button := world_level.get("_practice_settings_button") as Button
	var impact_button := loadout_buttons.get("impact_drill") as Button
	var mode_row := starter_mode_button.get_parent() as HBoxContainer if starter_mode_button != null else null
	var row := impact_button.get_parent() as HBoxContainer if impact_button != null else null
	if panel == null or status == null or mode_row == null or row == null \
		or advanced_mode_button == null or start_practice_button == null or settings_button == null or impact_button == null:
		_check("practice READY card exposes mode, status, and loadout rows", false)
		return
	var panel_rect := panel.get_global_rect()
	var status_rect := status.get_global_rect()
	var mode_row_rect := mode_row.get_global_rect()
	var row_rect := row.get_global_rect()
	var viewport_rect := get_viewport().get_visible_rect()
	var panel_fits := panel_rect.position.x >= viewport_rect.position.x - 1.0 and panel_rect.position.y >= viewport_rect.position.y - 1.0 \
		and panel_rect.end.x <= viewport_rect.end.x + 1.0 and panel_rect.end.y <= viewport_rect.end.y + 1.0
	var status_inside := status_rect.position.x >= panel_rect.position.x - 1.0 \
		and status_rect.end.x <= panel_rect.end.x + 1.0 \
		and status_rect.position.y >= panel_rect.position.y - 1.0 \
		and status_rect.end.y <= panel_rect.end.y + 1.0
	var row_inside := row_rect.position.x >= panel_rect.position.x - 1.0 \
		and row_rect.end.x <= panel_rect.end.x + 1.0 \
		and row_rect.position.y >= panel_rect.position.y - 1.0 \
		and row_rect.end.y <= panel_rect.end.y + 1.0
	var mode_row_inside := mode_row_rect.position.x >= panel_rect.position.x - 1.0 \
		and mode_row_rect.end.x <= panel_rect.end.x + 1.0 \
		and mode_row_rect.position.y >= panel_rect.position.y - 1.0 \
		and mode_row_rect.end.y <= panel_rect.end.y + 1.0
	var mode_buttons_fit := mode_row.get_child_count() == 4 \
		and mode_row.get_child(0) == starter_mode_button \
		and mode_row.get_child(1) == advanced_mode_button \
		and mode_row.get_child(2) == start_practice_button \
		and mode_row.get_child(3) == settings_button \
		and mode_row.get_combined_minimum_size().x <= mode_row.size.x + 1.0 \
		and starter_mode_button.text.contains("基础对练") \
		and advanced_mode_button.text.contains("进阶对练") \
		and start_practice_button.text.begins_with("开始")
	for mode_button: Button in [starter_mode_button, advanced_mode_button, start_practice_button, settings_button]:
		if not mode_button.is_visible_in_tree():
			continue
		var mode_button_rect := mode_button.get_global_rect()
		mode_buttons_fit = mode_buttons_fit \
			and mode_button.get_combined_minimum_size().x <= mode_button.size.x + 1.0 \
			and mode_button.get_combined_minimum_size().y <= mode_button.size.y + 1.0 \
			and mode_button_rect.position.x >= mode_row_rect.position.x - 1.0 \
			and mode_button_rect.end.x <= mode_row_rect.end.x + 1.0 \
			and mode_button_rect.position.y >= mode_row_rect.position.y - 1.0 \
			and mode_button_rect.end.y <= mode_row_rect.end.y + 1.0
	var buttons_fit := row.get_child_count() == 4 \
		and row.get_combined_minimum_size().x <= row.size.x + 1.0
	for child: Node in row.get_children():
		var button := child as Button
		if button == null or not button.is_visible_in_tree():
			buttons_fit = false
			continue
		var button_rect := button.get_global_rect()
		buttons_fit = buttons_fit \
			and button.get_combined_minimum_size().x <= button.size.x + 1.0 \
			and button.get_combined_minimum_size().y <= button.size.y + 1.0 \
			and button_rect.position.x >= row_rect.position.x - 1.0 \
			and button_rect.end.x <= row_rect.end.x + 1.0
	var panel_style := panel.get_theme_stylebox("panel")
	var style_matches := (panel_style is StyleBoxFlat \
		and (panel_style as StyleBoxFlat).bg_color == Color("101b17")) if high_contrast else ( \
		panel_style is StyleBoxTexture if ink_enabled else not panel_style is StyleBoxTexture)
	var collapsed_controls_visible := start_practice_button.is_visible_in_tree() and settings_button.is_visible_in_tree() \
		and not starter_mode_button.is_visible_in_tree() and not advanced_mode_button.is_visible_in_tree() \
		and not status.is_visible_in_tree() and not row.is_visible_in_tree()
	var expanded_controls_visible := starter_mode_button.is_visible_in_tree() and advanced_mode_button.is_visible_in_tree() \
		and start_practice_button.is_visible_in_tree() and settings_button.is_visible_in_tree() \
		and status.is_visible_in_tree() and row.is_visible_in_tree()
	var expected_visibility := expanded_controls_visible if expanded else collapsed_controls_visible
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	_check("practice card (%s, %s) fits 640x360 at UI14" % ["expanded" if expanded else "collapsed", "high contrast" if high_contrast else "paper/native"],
		is_equal_approx(viewport_size.x, 640.0) and is_equal_approx(viewport_size.y, 360.0)
		and panel_fits and mode_row_inside and expected_visibility and mode_buttons_fit)
	if expanded:
		_check("expanded status and advanced options fit with readable wrapped copy",
			status_inside and row_inside and status_rect.size.y >= status.get_combined_minimum_size().y - 1.0
			and status.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART
			and status.get_line_count() >= 2 and status.get_visible_line_count() == status.get_line_count()
			and mode_row.get_index() < status.get_index() and row.get_index() > status.get_index()
			and buttons_fit)
	_check("practice card keeps its expected contrast/paper panel treatment",
		style_matches)


func _check_resolution(size: Vector2i) -> void:
	var viewport := get_viewport()
	viewport.size = size
	await get_tree().process_frame
	await get_tree().process_frame
	_ui.call("_layout_modal")
	await get_tree().process_frame
	var panel := _ui.find_child("JournalPanel", true, false) as Control
	var strip := _ui.find_child("InteractionPanel", true, false) as Control
	var panel_rect := panel.get_global_rect() if panel != null else Rect2()
	var strip_rect := strip.get_global_rect() if strip != null else Rect2()
	var fitted := (panel != null and strip != null
		and panel_rect.position.x >= -1.0 and panel_rect.position.y >= -1.0
		and panel_rect.end.x <= float(size.x) + 1.0 and panel_rect.end.y <= float(size.y) + 1.0
		and strip_rect.position.x >= -1.0 and strip_rect.position.y >= -1.0
		and strip_rect.end.x <= float(size.x) + 1.0 and strip_rect.end.y <= float(size.y) + 1.0)
	if not fitted:
		print("W4_UI_BOUNDS size=", size, " panel=", panel_rect, " strip=", strip_rect)
	_check("modal and control strip fit viewport %dx%d" % [size.x, size.y], fitted)


func _test_interaction_prompt_bindings() -> void:
	var original_interact_events: Array[InputEvent] = InputMap.action_get_events("interact")
	var original_talk_events: Array[InputEvent] = InputMap.action_get_events("character_talk")
	TranslationServer.set_locale("en")
	InputMap.action_erase_events("interact")
	InputMap.action_erase_events("character_talk")
	_add_physical_key_binding("interact", KEY_Q)
	_add_physical_key_binding("character_talk", KEY_E)
	_ui.call("clear_interaction_prompt")
	var hint := str(_ui.find_child("InteractionHint", true, false).text)
	_check("empty-target instruction follows the live action map without a duplicate action chip",
		hint.contains("At a marker") and hint.contains("Q interact") and hint.contains("E talk")
		and not hint.contains("   ·   "))
	TranslationServer.set_locale("zh_CN")
	_ui.call("clear_interaction_prompt")
	hint = str(_ui.find_child("InteractionHint", true, false).text)
	_check("empty-target instruction uses Chinese with the live action keys",
		hint.contains("靠近标记") and hint.contains("Q 互动") and hint.contains("E 交谈"))
	TranslationServer.set_locale("en")
	_ui.call("set_interaction_prompt", "附近目标：守门人", "Interact: Q · Talk: E")
	hint = str(_ui.find_child("InteractionHint", true, false).text)
	_check("target prompt preserves already-resolved labels when interact Q and talk E are swapped",
		hint.contains("守门人") and hint.contains("Interact: Q · Talk: E"))
	_ui.call("open_page", "help")
	InputMap.action_erase_events("interact")
	InputMap.action_erase_events("character_talk")
	_add_physical_key_binding("interact", KEY_M)
	_add_physical_key_binding("character_talk", KEY_Y)
	_ui.call("set_interaction_prompt", "附近目标：守门人", "Interact: M · Talk: Y")
	var refresh_wait := maxf(float(_ui.get("refresh_interval")), 0.05) + 0.1
	await get_tree().create_timer(refresh_wait).timeout
	hint = str(_ui.find_child("InteractionHint", true, false).text)
	var controls := str(_ui.find_child("ControlsHint", true, false).text)
	var help_interact := str(_ui.find_child("HelpBinding_interact", true, false).text)
	var help_talk := str(_ui.find_child("HelpBinding_talk", true, false).text)
	_check("HUD and open help automatically refresh after live action rebinds",
		hint.contains("Interact: M · Talk: Y") and not hint.contains("Interact: Q · Talk: E")
		and (controls.contains("M 互动") or controls.contains("M互动"))
		and (controls.contains("Y 角色对话") or controls.contains("Y角色对话"))
		and help_interact.contains("M") and help_talk.contains("Y"))
	InputMap.action_erase_events("interact")
	InputMap.action_erase_events("character_talk")
	for event: InputEvent in original_interact_events:
		InputMap.action_add_event("interact", event)
	for event: InputEvent in original_talk_events:
		InputMap.action_add_event("character_talk", event)
	await get_tree().create_timer(refresh_wait).timeout
	_ui.call("clear_interaction_prompt")
	_ui.call("refresh")
	TranslationServer.set_locale("it")
	_ui.call("clear_interaction_prompt")
	hint = str(_ui.find_child("InteractionHint", true, false).text)
	var current_interact_binding := str(_ui.call("_action_binding", "interact"))
	var current_talk_binding := str(_ui.call("_action_binding", "character_talk"))
	_check("empty-target Italian prompt localizes copy while preserving remapped controls",
		hint.contains("Vicino a un segno")
		and hint.contains("%s interagisci" % current_interact_binding.get_slice(" / ", 0))
		and hint.contains("%s parla" % current_talk_binding.get_slice(" / ", 0)))
	TranslationServer.set_locale("en")
	_ui.call("clear_interaction_prompt")


func _test_pause_controls_follow_remaps() -> void:
	var remapped_keys := {
		"move_right": KEY_D,
		"attack": KEY_K,
		"interact": KEY_M,
		"character_talk": KEY_Y,
		"inventory": KEY_O
	}
	var original_events: Dictionary = {}
	for action_name: String in remapped_keys:
		original_events[action_name] = InputMap.action_get_events(action_name)
		InputMap.action_erase_events(action_name)
		_add_physical_key_binding(action_name, int(remapped_keys[action_name]))
	_ui.call("refresh")
	var controls := str(_ui.find_child("ControlsHint", true, false).text)
	var pause_summary := str(_ui.find_child("PauseSummary", true, false).text)
	_check("pause and world control hints follow current movement, attack, interaction, talk and inventory bindings",
		controls.contains("D") and (controls.contains("K 攻击") or controls.contains("K攻击"))
		and (controls.contains("M 互动") or controls.contains("M互动"))
		and (controls.contains("Y 角色对话") or controls.contains("Y角色对话"))
		and pause_summary.contains("D") and pause_summary.contains("K 攻击")
		and pause_summary.contains("M 互动") and pause_summary.contains("Y 角色对话")
		and pause_summary.contains("O 行囊")
		and pause_summary.contains("Esc") and pause_summary.contains("返回游戏")
		and not pause_summary.contains("Esc 暂停")
		and pause_summary.contains("场景") and pause_summary.contains("资源")
		and not pause_summary.contains("A 攻击") and not pause_summary.contains("E 互动")
		and not pause_summary.contains("Q 角色对话"))
	for action_name: String in original_events:
		InputMap.action_erase_events(action_name)
		for event: InputEvent in original_events[action_name]:
			InputMap.action_add_event(action_name, event)
	_ui.call("refresh")


func _test_pause_summary_scroll() -> void:
	var viewport := get_viewport()
	var previous_size: Vector2i = viewport.size
	var previous_scale := float(_ui.get("_ui_text_scale"))
	var previous_contrast := bool(_ui.get("_high_contrast_ui"))
	viewport.size = Vector2i(640, 360)
	for scale_factor: float in [1.0, 1.4]:
		_ui.call("apply_accessibility_preferences", scale_factor, false)
		_ui.call("open_page", "pause")
		_ui.call("_layout_modal")
		for frame: int in range(4):
			await get_tree().process_frame
		var scroll := _ui.find_child("PauseSummaryScroll", true, false) as ScrollContainer
		var summary := _ui.find_child("PauseSummary", true, false) as Label
		var save := _ui.find_child("PausePageSaveButton", true, false) as Button
		_check("pause control reference wraps inside its scroll viewport at scale %s" % scale_factor,
			scroll != null and summary != null and summary.get_parent() == scroll
			and summary.autowrap_mode == TextServer.AUTOWRAP_ARBITRARY
			and scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED
			and summary.get_global_rect().end.x <= scroll.get_global_rect().end.x + 1.0
			and scroll.size.y > 0.0)
		if scroll != null:
			scroll.scroll_vertical = 10000
			await get_tree().process_frame
		_check("pause reference last line and save stay reachable at scale %s" % scale_factor,
			scroll != null and summary != null and save != null
			and summary.get_global_rect().end.y <= scroll.get_global_rect().end.y + 1.0
			and save.get_global_rect().end.y <= float(viewport.size.y)
			and summary.text.ends_with("右肩键行囊"))
		_ui.call("close_page")
	viewport.size = previous_size
	_ui.call("apply_accessibility_preferences", previous_scale, previous_contrast)
	await get_tree().process_frame


func _test_story_source_footer() -> void:
	var viewport := get_viewport()
	var previous_size: Vector2i = viewport.size
	var previous_scale := float(_ui.get("_ui_text_scale"))
	var previous_contrast := bool(_ui.get("_high_contrast_ui"))
	viewport.size = Vector2i(640, 360)
	_ui.call("apply_accessibility_preferences", 1.4, false)
	_ui.call("open_page", "story")
	_ui.call("_layout_modal")
	for frame: int in range(4):
		await get_tree().process_frame
	var buttons: Dictionary = _ui.get("_story_replay_buttons")
	var entries: Dictionary = _ui.get("_story_entry_by_id")
	var detail := _ui.find_child("StoryDetail", true, false) as Label
	var scroll := _ui.find_child("StoryReplayScroll", true, false) as ScrollContainer
	var tooltips_removed := not buttons.is_empty()
	var names_preserved := not buttons.is_empty()
	for event_id: String in buttons:
		var button := buttons[event_id] as Button
		var entry: Dictionary = entries.get(event_id, {})
		tooltips_removed = tooltips_removed and button != null and button.tooltip_text.is_empty()
		names_preserved = names_preserved and button != null \
			and button.name == str(entry.get("button_name", "Replay_%sButton" % event_id.trim_prefix("frm_event_")))
	_check("story chapter buttons have no floating source tooltip", tooltips_removed)
	_check("story replay button names remain unchanged", names_preserved)
	_check("keyboard focus scrolling stays enabled in the compact large-text layout",
		scroll != null and scroll.follow_focus and scroll.get_v_scroll_bar() != null
		and scroll.get_v_scroll_bar().max_value > 0.0)
	var event_ids: Array = buttons.keys()
	event_ids.sort()
	if detail == null or scroll == null or event_ids.size() < 2:
		_check("story footer fixture has a detail label and multiple chapters", false)
		_ui.call("close_page")
		viewport.size = previous_size
		_ui.call("apply_accessibility_preferences", previous_scale, previous_contrast)
		return
	var hover_id := str(event_ids[0])
	var hover_button := buttons[hover_id] as Button
	var hover_entry: Dictionary = entries.get(hover_id, {})
	hover_button.emit_signal("mouse_entered")
	var hover_copy := "条目：%s\n章节范围：%s" % [str(hover_entry.get("title", "")), str(hover_entry.get("source", ""))]
	_check("mouse entry identifies the hovered chapter and range in the fixed footer",
		detail.text == hover_copy)
	var focus_id := str(event_ids[-1])
	var focus_button := buttons[focus_id] as Button
	var focus_entry: Dictionary = entries.get(focus_id, {})
	var was_disabled := focus_button.disabled
	focus_button.disabled = false
	focus_button.grab_focus()
	for frame: int in range(4):
		await get_tree().process_frame
	var focus_rect := focus_button.get_global_rect()
	var scroll_rect := scroll.get_global_rect()
	var focus_copy := "条目：%s\n章节范围：%s" % [str(focus_entry.get("title", "")), str(focus_entry.get("source", ""))]
	_check("keyboard focus identifies its own chapter and range in the fixed footer",
		detail.text == focus_copy)
	_check("keyboard focus scrolls an offscreen chapter row fully into view",
		scroll.follow_focus and focus_rect.position.y >= scroll_rect.position.y - 1.0
		and focus_rect.end.y <= scroll_rect.end.y + 1.0)
	focus_button.disabled = was_disabled
	_ui.call("_refresh_all", false)
	_check("periodic story refresh preserves the current footer chapter range",
		detail.text == focus_copy)
	_ui.call("close_page")
	viewport.size = previous_size
	_ui.call("apply_accessibility_preferences", previous_scale, previous_contrast)
	await get_tree().process_frame


func _test_controller_ui_dispatch() -> void:
	var inventory := InputEventJoypadButton.new()
	inventory.button_index = JOY_BUTTON_RIGHT_SHOULDER
	inventory.pressed = true
	_check("right shoulder event matches the mapped inventory action", inventory.is_action_pressed("inventory"))
	_ui.call("_unhandled_input", inventory)
	_check("gamepad inventory action opens the journal and pauses the world",
		bool(_ui.get("_modal_open")) and str(_ui.get("_current_page")) == "inventory"
		and get_tree().paused)

	var cancel := InputEventJoypadButton.new()
	cancel.button_index = JOY_BUTTON_B
	cancel.pressed = true
	_check("gamepad back button matches the mapped cancel action", cancel.is_action_pressed("ui_cancel"))
	_ui.call("_unhandled_input", cancel)
	_check("gamepad back button closes the journal and resumes the world",
		not bool(_ui.get("_modal_open")) and not get_tree().paused)
	_ui.call("_unhandled_input", cancel)
	_check("gamepad back button opens the pause page from gameplay",
		bool(_ui.get("_modal_open")) and str(_ui.get("_current_page")) == "pause"
		and get_tree().paused)
	_ui.call("_unhandled_input", cancel)
	_check("gamepad back button can close the pause page",
		not bool(_ui.get("_modal_open")) and not get_tree().paused)


func _test_dialogue_hud_visibility() -> void:
	var strip := _ui.find_child("InteractionPanel", true, false) as Control
	var quick_actions := _ui.find_child("QuickActions", true, false) as Control
	_check("FRM contextual interaction strip is visible while duplicate quick actions stay hidden",
		strip != null and strip.visible and quick_actions != null and not quick_actions.is_visible_in_tree())
	var balloon := Node.new()
	balloon.name = "ActiveDialogueBalloonFixture"
	_world.active_character_balloon = balloon
	_world.add_child(balloon)
	_ui.call("refresh")
	_check("active dialogue hides the bottom interaction strip and its five shortcuts",
		strip != null and not strip.visible and quick_actions != null and not quick_actions.is_visible_in_tree())
	_world.active_character_balloon = null
	_world.remove_child(balloon)
	balloon.free()
	_ui.call("refresh")
	_check("closing dialogue restores the contextual strip without duplicate quick actions",
		strip != null and strip.visible and quick_actions != null and not quick_actions.is_visible_in_tree())
	var family_balloon := Node.new()
	family_balloon.name = "ActiveFamilyDialogueBalloonFixture"
	_world._family_dialogue_balloon = family_balloon
	_world.add_child(family_balloon)
	_ui.call("refresh")
	_check("active family dialogue hides the bottom interaction strip and its five shortcuts",
		strip != null and not strip.visible and quick_actions != null and not quick_actions.is_visible_in_tree())
	_world._family_dialogue_balloon = null
	_world.remove_child(family_balloon)
	family_balloon.free()
	_ui.call("refresh")
	_check("closing family dialogue restores the contextual strip without duplicate quick actions",
		strip != null and strip.visible and quick_actions != null and not quick_actions.is_visible_in_tree())


func _test_frm_bottom_strip_avoids_player() -> void:
	var viewport := get_viewport()
	var original_size: Vector2i = viewport.size
	var original_canvas_transform: Transform2D = viewport.canvas_transform
	var previous_position := _player.position
	var previous_scale := float(_ui.get("_ui_text_scale"))
	var previous_contrast := bool(_ui.get("_high_contrast_ui"))
	viewport.size = Vector2i(640, 360)
	viewport.canvas_transform = Transform2D(1.0, Vector2(37.0, -11.0))
	_ui.call("apply_accessibility_preferences", 1.4, previous_contrast)
	await get_tree().process_frame
	await get_tree().process_frame
	var panel := _ui.find_child("InteractionPanel", true, false) as Control
	var label := _ui.find_child("InteractionHint", true, false) as Label
	var menu := _ui.find_child("ValleyMenuButton", true, false) as Button
	_check("FRM bottom-strip fixture has a measurable player sprite and visible menu",
		panel != null and label != null and menu != null and menu.is_visible_in_tree()
		and _ui.call("_player_visual_screen_rect", _player) is Rect2)
	_ui.call("set_interaction_prompt", "附近目标：守门人 · 按 E 交谈", "Interact: Q · Talk: E")
	_place_player_at_screen(Vector2(120.0, float(viewport.size.y) - 24.0))
	_ui.call("refresh")
	await get_tree().process_frame
	await get_tree().process_frame
	var sprite_rect: Rect2 = _ui.call("_player_visual_screen_rect", _player)
	var strip_rect := panel.get_global_rect() if panel != null else Rect2()
	var original_player_rect := sprite_rect
	var shifted_canvas_transform := viewport.canvas_transform
	shifted_canvas_transform.origin.x += 16.0
	viewport.canvas_transform = shifted_canvas_transform
	await get_tree().process_frame
	var camera_shifted_player_rect: Rect2 = _ui.call("_player_visual_screen_rect", _player)
	_check("player sprite screen bounds follow the active camera canvas transform",
		is_equal_approx(camera_shifted_player_rect.position.x, original_player_rect.position.x + 16.0))
	shifted_canvas_transform.origin.x -= 16.0
	viewport.canvas_transform = shifted_canvas_transform
	await get_tree().process_frame
	_check("left-side player moves the compact FRM strip to the clear right side",
		panel != null and int(_ui.get("_interaction_panel_compact_side")) == 1
		and strip_rect.position.x >= sprite_rect.end.x + 11.0
		and strip_rect.size.x < float(viewport.size.x) - 20.0)
	_check("compact strip keeps its contextual copy and travel-menu action in the viewport",
		label != null and label.text.contains("附近目标：守门人") and menu != null
		and menu.is_visible_in_tree() and strip_rect.end.x <= float(viewport.size.x) + 1.0
		and strip_rect.position.x >= -1.0)
	_place_player_at_screen(Vector2(float(viewport.size.x) - 120.0, float(viewport.size.y) - 24.0))
	_ui.call("refresh")
	await get_tree().process_frame
	await get_tree().process_frame
	sprite_rect = _ui.call("_player_visual_screen_rect", _player)
	strip_rect = panel.get_global_rect() if panel != null else Rect2()
	_check("right-side player moves the compact FRM strip to the clear left side",
		panel != null and int(_ui.get("_interaction_panel_compact_side")) == -1
		and strip_rect.end.x <= sprite_rect.position.x - 11.0
		and strip_rect.position.x >= -1.0)
	_place_player_at_screen(Vector2(float(viewport.size.x) * 0.5, float(viewport.size.y) - 24.0))
	_ui.call("refresh")
	await get_tree().process_frame
	await get_tree().process_frame
	_check("small movement around the midpoint keeps the clear side stable",
		int(_ui.get("_interaction_panel_compact_side")) == -1)
	_place_player_at_screen(Vector2(float(viewport.size.x) * 0.5 - 90.0, float(viewport.size.y) - 24.0))
	_ui.call("refresh")
	await get_tree().process_frame
	await get_tree().process_frame
	_check("crossing the hysteresis band selects the opposite clear side",
		int(_ui.get("_interaction_panel_compact_side")) == 1)
	_place_player_at_screen(Vector2(float(viewport.size.x) * 0.5, float(viewport.size.y) - 24.0))
	_ui.call("refresh")
	await get_tree().process_frame
	await get_tree().process_frame
	sprite_rect = _ui.call("_player_visual_screen_rect", _player)
	strip_rect = panel.get_global_rect() if panel != null else Rect2()
	_check("small viewport and enlarged text keep the strip clear, wrapped and inside the viewport",
		panel != null and not strip_rect.intersects(sprite_rect)
		and strip_rect.position.x >= -1.0 and strip_rect.end.x <= float(viewport.size.x) + 1.0
		and strip_rect.position.y >= 0.0 and strip_rect.end.y <= float(viewport.size.y) + 1.0
		and label != null and label.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART)
	_place_player_at_screen(Vector2(120.0, 100.0))
	_ui.call("refresh")
	await get_tree().process_frame
	await get_tree().process_frame
	strip_rect = panel.get_global_rect() if panel != null else Rect2()
	_check("leaving the overlap restores the full-width FRM strip",
		panel != null and int(_ui.get("_interaction_panel_compact_side")) == 0
		and strip_rect.position.x <= 9.0 and strip_rect.end.x >= float(viewport.size.x) - 9.0)
	_place_player_at_screen(Vector2(120.0, float(viewport.size.y) - 24.0))
	_player.remove_from_group(Const.GROUP.PLAYER)
	_ui.call("refresh")
	await get_tree().process_frame
	strip_rect = panel.get_global_rect() if panel != null else Rect2()
	_check("missing player visual keeps the full-width FRM layout",
		panel != null and int(_ui.get("_interaction_panel_compact_side")) == 0
		and strip_rect.position.x <= 9.0 and strip_rect.end.x >= float(viewport.size.x) - 9.0)
	_player.add_to_group(Const.GROUP.PLAYER)
	var frm_hud := _world.get_node_or_null("FRMWorldHUD")
	if frm_hud != null:
		_world.remove_child(frm_hud)
	_ui.call("refresh")
	await get_tree().process_frame
	strip_rect = panel.get_global_rect() if panel != null else Rect2()
	_check("non-FRM scene retains the existing full-width interaction layout",
		panel != null and int(_ui.get("_interaction_panel_compact_side")) == 0
		and strip_rect.position.x <= 9.0 and strip_rect.end.x >= float(viewport.size.x) - 9.0)
	if frm_hud != null:
		_world.add_child(frm_hud)
	# Match the actual Windows client/canvas ratio. Window.size is physical;
	# bottom-strip anchors and sprite canvas coordinates remain logical.
	if viewport is Window:
		var window := viewport as Window
		var original_content_size := window.content_scale_size
		var original_content_mode := window.content_scale_mode
		window.content_scale_size = Vector2i(640, 360)
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		window.size = Vector2i(1024, 576)
		await get_tree().process_frame
		await get_tree().process_frame
		_place_player_at_screen(Vector2(530.0, 342.0))
		_ui.call("set_interaction_prompt", "离开七玄门，带药与书信返乡 · 按 E", "")
		_ui.call("refresh")
		await get_tree().process_frame
		await get_tree().process_frame
		sprite_rect = _ui.call("_player_visual_screen_rect", _player)
		strip_rect = panel.get_global_rect() if panel != null else Rect2()
		_check("stretched Windows client uses logical coordinates and keeps a readable bottom strip",
			window.size.x == 1024 and is_equal_approx(window.get_visible_rect().size.x, 640.0)
			and panel != null and strip_rect.size.x >= 300.0
			and strip_rect.position.y >= 0.0 and strip_rect.end.y <= 361.0
			and not strip_rect.intersects(sprite_rect))
		window.content_scale_size = original_content_size
		window.content_scale_mode = original_content_mode
	viewport.canvas_transform = original_canvas_transform
	viewport.size = original_size
	_player.position = previous_position
	_ui.call("apply_accessibility_preferences", previous_scale, previous_contrast)
	_ui.call("clear_interaction_prompt")
	_ui.call("refresh")
	await get_tree().process_frame
	await get_tree().process_frame


func _place_player_at_screen(screen_position: Vector2) -> void:
	var current_transform := _player.get_global_transform_with_canvas()
	_player.position += current_transform.basis_xform_inv(screen_position - current_transform.origin)


func _test_cancel_from_focused_search() -> void:
	var focus_fixture := Button.new()
	focus_fixture.name = "CancelFocusFixture"
	focus_fixture.text = "返回焦点"
	focus_fixture.focus_mode = Control.FOCUS_ALL
	_world.add_child(focus_fixture)
	await get_tree().process_frame
	focus_fixture.grab_focus()
	var opened := bool(_ui.call("open_page", "quests"))
	await get_tree().process_frame
	var quest_search := _ui.find_child("QuestSearch", true, false) as LineEdit
	_check("quest page focuses its search field before Escape", opened
		and quest_search != null and get_viewport().gui_get_focus_owner() == quest_search
		and bool(_ui.get("_modal_open")) and get_tree().paused
		and not bool(_ui.call("_external_settings_open")) and not bool(_ui.call("_story_is_active")))
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.physical_keycode = KEY_ESCAPE
	escape.pressed = true
	Input.parse_input_event(escape)
	await get_tree().process_frame
	_check("real ui_cancel input closes the focused search modal and restores visible focus",
		not bool(_ui.get("_modal_open")) and not get_tree().paused
		and get_viewport().gui_get_focus_owner() == focus_fixture)
	var release := InputEventKey.new()
	release.keycode = KEY_ESCAPE
	release.physical_keycode = KEY_ESCAPE
	release.pressed = false
	Input.parse_input_event(release)
	focus_fixture.queue_free()
	await get_tree().process_frame


func _add_physical_key_binding(action_name: StringName, physical_keycode: int) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = physical_keycode
	InputMap.action_add_event(action_name, event)


func _finish() -> void:
	print("W4_UI_RESULT passed=", passed, " failed=", failures.size())
	if is_instance_valid(_ui):
		_ui.queue_free()
	if is_instance_valid(_player):
		_player.queue_free()
	if is_instance_valid(_world):
		_world.queue_free()
	await get_tree().process_frame
	get_tree().quit(0 if failures.is_empty() else 2)


func _test_story_replay_list_layout() -> void:
	var viewport := get_viewport()
	var previous_size: Vector2i = viewport.size
	var previous_scale := float(_ui.get("_ui_text_scale"))
	var previous_contrast := bool(_ui.get("_high_contrast_ui"))
	viewport.size = Vector2i(640, 360)
	var buttons: Dictionary = _ui.get("_story_replay_buttons")
	var status_labels: Dictionary = _ui.get("_story_replay_status_labels")
	var entries: Dictionary = _ui.get("_story_entry_by_id")
	for scale_factor: float in [1.0, 1.4]:
		_ui.call("apply_accessibility_preferences", scale_factor, false)
		_ui.call("open_page", "story")
		_ui.call("_layout_modal")
		for frame: int in range(4):
			await get_tree().process_frame
		var scroll := _ui.find_child("StoryReplayScroll", true, false) as ScrollContainer
		var detail := _ui.find_child("StoryDetail", true, false) as Label
		var viewport_rect := scroll.get_global_rect() if scroll != null else Rect2()
		var horizontal_bar := scroll.get_h_scroll_bar() if scroll != null else null
		var vertical_bar := scroll.get_v_scroll_bar() if scroll != null else null
		_check("story list disables unnecessary horizontal scrolling at scale %s" % scale_factor,
			scroll != null and scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED
			and horizontal_bar != null and not horizontal_bar.visible)
		_check("story list receives modal height while its note keeps natural height at scale %s" % scale_factor,
			scroll != null and detail != null and scroll.size.y > 72.0
			and detail.size.y <= detail.get_combined_minimum_size().y + 1.0)
		_check("story list follows keyboard focus at scale %s" % scale_factor,
			scroll != null and scroll.follow_focus)
		_check("story entries remain vertically scrollable at scale %s" % scale_factor,
			vertical_bar != null and vertical_bar.max_value > 0.0)
		var entry_rows_fit := not buttons.is_empty() and buttons.size() == status_labels.size()
		var controls_remain_focusable := entry_rows_fit
		for event_id: String in buttons:
			var button := buttons[event_id] as Button
			var status := status_labels.get(event_id) as Label
			var row := button.get_parent() as HBoxContainer if button != null else null
			var row_rect := row.get_global_rect() if row != null else Rect2()
			var status_rect := status.get_global_rect() if status != null else Rect2()
			var entry: Dictionary = entries.get(event_id, {})
			var title_font := button.get_theme_font("font") if button != null else null
			var title_width := title_font.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, button.get_theme_font_size("font_size")).x \
				if title_font != null else INF
			var button_style := button.get_theme_stylebox("normal") if button != null else null
			var title_min_width := title_width + (button_style.get_content_margin(SIDE_LEFT) + button_style.get_content_margin(SIDE_RIGHT) if button_style != null else 0.0)
			entry_rows_fit = entry_rows_fit and button != null and status != null and row != null \
				and button.text == str(entry.get("title", "")) \
				and title_min_width <= button.size.x + 1.0 \
				and status.get_combined_minimum_size().x <= status.size.x + 1.0 \
				and status_rect.end.x <= viewport_rect.end.x + 1.0 \
				and row_rect.end.x <= viewport_rect.end.x + 1.0 \
				and status.text in ["已记录", "记录需检查", "尚未完成", "存档未载入"]
			controls_remain_focusable = controls_remain_focusable and button != null \
				and button.focus_mode == Control.FOCUS_ALL \
				and button.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS
		_check("story title and completion status stay fully visible in each row at scale %s" % scale_factor,
			entry_rows_fit)
		_check("story replay buttons keep keyboard focus and native text trimming at scale %s" % scale_factor,
			controls_remain_focusable)
		_ui.call("close_page")
	viewport.size = previous_size
	_ui.call("apply_accessibility_preferences", previous_scale, previous_contrast)
	await get_tree().process_frame
