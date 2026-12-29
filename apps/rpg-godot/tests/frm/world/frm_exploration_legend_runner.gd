extends Node
## Focused regression for the scene-local exploration symbol key.

const InkUi = preload("res://scripts/ui/frm_ui_ink_trial.gd")

var passed := 0
var failures: Array[String] = []


class CancelInputProbe extends Node:
	var cancel_press_count := 0

	func _unhandled_key_input(event: InputEvent) -> void:
		if event.is_action_pressed("ui_cancel"):
			cancel_press_count += 1


func _ready() -> void:
	call_deferred("_run")


func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("EXPLORATION_LEGEND_PASS ", label)
	else:
		failures.append(label)
		push_error("EXPLORATION_LEGEND_FAIL " + label)


func _run() -> void:
	var ink_art_enabled := InkUi.enabled()
	var map_scene := load("res://scenes/levels/frm_exploration_map.tscn") as PackedScene
	var legend_scene := load("res://scenes/ui/frm_exploration_legend.tscn") as PackedScene
	_check("exploration map and its local legend scenes load", map_scene != null and legend_scene != null)
	if map_scene == null or legend_scene == null:
		_finish()
		return

	var map_root := map_scene.instantiate() as FRMExplorationMap
	_check("exploration map includes the presentation child", map_root.get_node_or_null("ExplorationLegend") != null)
	add_child(map_root)
	await get_tree().process_frame
	var navigation_panel := map_root.get_node_or_null("NavigationHintLayer/NavigationHintScreen/NavigationHint") as PanelContainer
	var navigation_label := map_root.get("_navigation_target_label") as Label
	map_root.apply_accessibility_preferences(1.0, true)
	var navigation_high_contrast := navigation_panel.get_theme_stylebox("panel") as StyleBoxFlat if navigation_panel != null else null
	_check("map joins the existing accessibility callback and keeps navigation text on a contrast-safe surface",
		map_root.is_in_group("player_rpg_ui") and navigation_high_contrast != null
		and navigation_label != null
		and navigation_high_contrast.get_border_width(SIDE_LEFT) == (3 if ink_art_enabled else 1)
		and _color_near(navigation_high_contrast.bg_color, Color("202a29") if ink_art_enabled else Color(0.055, 0.08, 0.07, 0.94))
		and _color_near(navigation_label.get_theme_color("font_color"), Color("fffdf3") if ink_art_enabled else Color("f4edda")))
	map_root.apply_accessibility_preferences(1.0, false)
	var navigation_restored: StyleBox = navigation_panel.get_theme_stylebox("panel") if navigation_panel != null else null
	_check("map restores its paper navigation style when contrast mode is disabled",
		(navigation_restored is StyleBoxTexture) == ink_art_enabled
		and navigation_label != null
		and _color_near(navigation_label.get_theme_color("font_color"), InkUi.INK if ink_art_enabled else Color("f4edda")))
	var navigation_caption := map_root.get("_navigation_caption") as Label
	var navigation_direction := map_root.get("_navigation_direction") as Label
	var discovery_panel := map_root.get("_discovery_notice_panel") as PanelContainer
	var discovery_label := map_root.get("_discovery_notice_label") as Label
	var map_reference_size := get_viewport().get_visible_rect().size
	_check("map navigation fits its short content at 100 percent and keeps readable text",
		navigation_panel.size.x < 192.0 and navigation_panel.size.y <= 52.0
		and navigation_caption.get_theme_font_size("font_size") == 9
		and navigation_direction.get_theme_font_size("font_size") == 20
		and navigation_label.get_theme_font_size("font_size") == 11
		and discovery_panel.size.is_equal_approx(Vector2(320.0, 36.0))
		and discovery_label.get_theme_font_size("font_size") == 15)
	map_root.apply_accessibility_preferences(1.4, false)
	navigation_label.text = "返回七玄门山路"
	map_root._fit_navigation_hint_panel()
	var short_copy_size := navigation_panel.size
	await get_tree().process_frame
	_check("140 percent nearest-place guidance uses a compact natural width and height",
		short_copy_size.x < 192.0 and short_copy_size.y < 52.0 * 1.4
		and navigation_label.get_theme_font_size("font_size") == 15
		and navigation_label.get_global_rect().end.x <= navigation_panel.get_global_rect().end.x
		and navigation_label.get_global_rect().end.y <= navigation_panel.get_global_rect().end.y)
	navigation_label.text = "前往神手谷深处寻找药草台并避开湿滑岩壁"
	map_root._fit_navigation_hint_panel()
	discovery_label.text = "发现 · 石壁药草台"
	discovery_panel.show()
	await get_tree().process_frame
	var navigation_area: Rect2 = map_root._navigation_visible_area(map_reference_size)
	var navigation_bounds: Rect2 = map_root._navigation_panel_center_bounds(map_reference_size, navigation_panel.size)
	var bounded_navigation_rect := Rect2(navigation_bounds.get_center() - navigation_panel.size * 0.5, navigation_panel.size)
	var discovery_rect := discovery_panel.get_global_rect()
	_check("maximum text scale grows navigation height for longer wrapped copy",
		navigation_panel.size.x <= 192.0 * 1.4 and navigation_panel.size.y > short_copy_size.y
		and navigation_caption.get_theme_font_size("font_size") == 13
		and navigation_direction.get_theme_font_size("font_size") == 28
		and navigation_label.get_theme_font_size("font_size") == 15
		and navigation_label.get_combined_minimum_size().y <= navigation_label.size.y
		and navigation_label.get_global_rect().end.x <= navigation_panel.get_global_rect().end.x
		and navigation_label.get_global_rect().end.y <= navigation_panel.get_global_rect().end.y)
	_check("scaled navigation hint stays inside the map HUD safe area",
		navigation_area.encloses(bounded_navigation_rect))
	_check("discovery notice scales and stays inside the HUD safe area",
		discovery_label.get_theme_font_size("font_size") == 21
		and discovery_rect.size.x > 320.0 and discovery_rect.size.y > 36.0
		and navigation_area.encloses(discovery_rect)
		and discovery_label.get_combined_minimum_size().y <= discovery_label.size.y
		and discovery_label.get_global_rect().end.x <= discovery_rect.end.x
		and discovery_label.get_global_rect().end.y <= discovery_rect.end.y)
	map_root.apply_accessibility_preferences(1.0, false)
	map_root.queue_free()
	await get_tree().process_frame

	var legend := legend_scene.instantiate() as CanvasLayer
	_check("legend is an independent presentation-only CanvasLayer", legend != null and legend.layer == 16)
	if legend == null:
		_finish()
		return
	add_child(legend)
	var cancel_probe := CancelInputProbe.new()
	add_child(cancel_probe)
	var higher_modal_focus := Button.new()
	higher_modal_focus.name = "HigherModalFocus"
	add_child(higher_modal_focus)
	await get_tree().process_frame

	var panel := legend.find_child("LegendPanel", true, false) as PanelContainer
	var toggle := legend.find_child("LegendToggle", true, false) as Button
	var close_button := legend.find_child("Close", true, false) as Button
	var primary := legend.find_child("PrimaryRoute", true, false) as Label
	var alternate := legend.find_child("AlternateRoute", true, false) as Label
	var interaction := legend.find_child("WorldInteraction", true, false) as Label
	var primary_swatch := legend.find_child("PrimarySwatch", true, false) as Control
	var alternate_swatch := legend.find_child("AlternateSwatch", true, false) as Control
	var approach_swatch := legend.find_child("ApproachSwatch", true, false) as Control
	var interaction_swatch := legend.find_child("WorldInteractionSwatch", true, false) as Control
	var undiscovered := legend.find_child("Undiscovered", true, false) as Label
	var discovered := legend.find_child("Discovered", true, false) as Label
	var approach_trail := legend.find_child("ApproachTrail", true, false) as Label
	var hazard := legend.find_child("Hazard", true, false) as Label
	var content := legend.find_child("Content", true, false) as Control
	var scroll := legend.find_child("ContentScroll", true, false) as ScrollContainer
	var entries := legend.find_child("Entries", true, false) as Control
	var reference_size := Vector2(
		float(ProjectSettings.get_setting("display/window/size/viewport_width", 640)),
		float(ProjectSettings.get_setting("display/window/size/viewport_height", 360)))
	_check("legend joins the existing local accessibility callback group", legend.is_in_group("player_rpg_ui"))
	_check("legend listens for viewport changes", get_viewport().size_changed.is_connected(Callable(legend, "_on_viewport_size_changed")))
	legend.apply_accessibility_preferences(1.0, false)
	await get_tree().process_frame
	legend.apply_accessibility_preferences(0.9, false)
	await get_tree().process_frame
	_check("minimum text scale reaches every legend label and button",
		primary != null and primary.get_theme_font_size("font_size") == 8
		and interaction != null and interaction.get_theme_font_size("font_size") == 8
		and toggle != null and toggle.get_theme_font_size("font_size") == 9
		and close_button != null and close_button.get_theme_font_size("font_size") == 8)
	legend.apply_accessibility_preferences(1.0, false)
	await get_tree().process_frame
	_check("map legend button describes itself without a hover tooltip",
		panel != null and not panel.visible and toggle != null and toggle.visible
		and toggle.text.contains("地图图例") and toggle.tooltip_text.is_empty())
	_check("legend entry and popover stay in the clear left gutter between HUD bands",
		toggle != null and panel != null
		and toggle.position.y >= 100.0 and toggle.size.x <= 116.0
		and toggle.get_rect().end.x <= 170.0
		and toggle.get_rect().end.y <= 135.0
		and panel.position.y >= 135.0 and panel.get_rect().end.x <= 170.0
		and panel.get_rect().end.y <= 248.0)
	_check("legend names A/B as map lines and distinguishes them from E interactables",
		interaction != null and interaction.text.contains("E") and interaction.text.contains("互动目标")
		and primary != null and primary.text.contains("地图线 A")
		and alternate != null and alternate.text.contains("地图线 B"))
	_check("legend explains the two route line styles", primary != null and primary.text.contains("A 主路")
		and primary.text.contains("实线")
		and alternate != null and alternate.text.contains("B 绕行")
		and alternate.text.contains("虚线"))
	_check("route and connector swatches are drawn by the local map-style renderer",
		primary_swatch != null and int(primary_swatch.get("path_kind")) == 0
		and alternate_swatch != null and int(alternate_swatch.get("path_kind")) == 1
		and approach_swatch != null and int(approach_swatch.get("path_kind")) == 2
		and interaction_swatch != null and int(interaction_swatch.get("path_kind")) == 3)
	_check("legend distinguishes undiscovered, recorded, and caution markers",
		undiscovered != null and undiscovered.text.contains("未探寻")
		and discovered != null and discovered.text.contains("已记录")
		and hazard != null and hazard.text.contains("需留意"))
	_check("legend explains the thick connector path",
		approach_trail != null and approach_trail.text.contains("接驳")
		and approach_trail.text.contains("目标") and approach_trail.text.contains("粗虚线"))
	_check("legend keeps the same route/discovery palette as the map",
		primary != null and _color_near(primary.get_theme_color("font_color"), InkUi.INK if ink_art_enabled else Color("d7bd82"))
		and alternate != null and _color_near(alternate.get_theme_color("font_color"), InkUi.INK if ink_art_enabled else Color("a5c1ac"))
		and undiscovered != null and _color_near(undiscovered.get_theme_color("font_color"), InkUi.INK if ink_art_enabled else Color("e1bd70"))
		and discovered != null and _color_near(discovered.get_theme_color("font_color"), InkUi.INK if ink_art_enabled else Color("8bb9a0"))
		and hazard != null and _color_near(hazard.get_theme_color("font_color"), InkUi.INK if ink_art_enabled else Color("d2a25e")))
	panel.show()
	await get_tree().process_frame
	legend.apply_accessibility_preferences(1.4, false)
	await _wait_for_panel_fit(legend)
	_check("maximum text scale reaches the legend labels and button",
		primary != null and primary.get_theme_font_size("font_size") == 13
		and interaction != null and interaction.get_theme_font_size("font_size") == 13
		and toggle != null and toggle.get_theme_font_size("font_size") == 14)
	var toggle_font := toggle.get_theme_font("font") if toggle != null else ThemeDB.fallback_font
	var toggle_text_width := toggle_font.get_string_size(
		toggle.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x if toggle != null else INF
	_check("compact map help button keeps its label readable at maximum text scale",
		toggle != null and toggle.size.x <= 116.0 and toggle_text_width <= toggle.size.x - 16.0)
	_check("maximum text scale grows the panel to contain its wrapped content",
		content != null and panel != null and content.get_combined_minimum_size().y <= panel.size.y - 8.0)
	_check("maximum text scale keeps the expanded panel inside the HUD gutter and viewport",
		panel != null and panel.get_global_rect().end.x <= 170.0
		and panel.get_global_rect().end.y <= reference_size.y)
	_check("wrapped connector copy remains inside the expanded panel",
		approach_trail != null and panel != null
		and approach_trail.get_global_rect().end.x <= panel.get_global_rect().end.x - 2.0)
	var max_scale_panel_height := panel.get_combined_minimum_size().y if panel != null else 0.0
	var compact_viewport := Vector2(reference_size.x, 120.0)
	legend._apply_viewport_geometry(compact_viewport, max_scale_panel_height)
	await get_tree().process_frame
	await get_tree().process_frame
	_check("compact viewport moves the open legend into view and keeps its toggle reachable",
		panel != null and toggle != null
		and panel.position.y >= 0.0 and panel.get_global_rect().end.y <= compact_viewport.y
		and toggle.position.y >= 0.0 and toggle.get_global_rect().end.y <= compact_viewport.y)
	_check("very short viewport constrains the content area and exposes a working scroll range",
		scroll != null and entries != null
		and scroll.custom_maximum_size.y < entries.get_combined_minimum_size().y
		and scroll.get_v_scroll_bar().max_value > 0.0)
	legend._apply_viewport_geometry(reference_size, max_scale_panel_height)
	await get_tree().process_frame
	var interaction_hud_fixture := CanvasLayer.new()
	interaction_hud_fixture.name = "InteractionHudFixture"
	add_child(interaction_hud_fixture)
	var interaction_screen := Control.new()
	interaction_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	interaction_hud_fixture.add_child(interaction_screen)
	var interaction_strip := PanelContainer.new()
	interaction_strip.name = "InteractionPanel"
	interaction_strip.anchor_left = 0.0
	interaction_strip.anchor_top = 1.0
	interaction_strip.anchor_right = 1.0
	interaction_strip.anchor_bottom = 1.0
	interaction_strip.offset_left = 8.0
	interaction_strip.offset_top = -62.0
	interaction_strip.offset_right = -8.0
	interaction_strip.offset_bottom = -8.0
	interaction_screen.add_child(interaction_strip)
	await get_tree().process_frame
	legend.apply_accessibility_preferences(1.4, true)
	await _wait_for_panel_fit(legend)
	var high_contrast_panel := panel.get_theme_stylebox("panel") as StyleBoxFlat if panel != null else null
	var high_contrast_focus := close_button.get_theme_stylebox("focus") as StyleBoxFlat if close_button != null else null
	_check("high contrast brightens text and strengthens panel and keyboard focus borders",
		primary != null and _color_near(primary.get_theme_color("font_color"), Color("fffdf3"))
		and high_contrast_panel != null and high_contrast_panel.get_border_width(SIDE_LEFT) == 3
		and _color_near(high_contrast_panel.border_color, Color("fff0a8"))
		and high_contrast_focus != null and high_contrast_focus.get_border_width(SIDE_LEFT) == 3
		and _color_near(high_contrast_focus.border_color, Color("fff0a8")))
	var interaction_safe_bottom := interaction_strip.get_global_rect().position.y - 8.0 if interaction_strip != null else -INF
	var fixed_close_rect := close_button.get_global_rect() if close_button != null else Rect2()
	var visible_scroll_rect := scroll.get_global_rect() if scroll != null else Rect2()
	_check("140 percent high-contrast legend keeps its close header and scroll viewport above the bottom interaction strip",
		interaction_strip != null and panel != null and close_button != null and scroll != null
		and panel.get_global_rect().end.y <= interaction_safe_bottom + 0.5
		and fixed_close_rect.position.y >= panel.get_global_rect().position.y
		and fixed_close_rect.end.y <= visible_scroll_rect.position.y
		and visible_scroll_rect.end.y <= interaction_safe_bottom + 0.5)
	if scroll != null:
		scroll.scroll_vertical = roundi(scroll.get_v_scroll_bar().max_value)
		await get_tree().process_frame
	var hazard_rect := hazard.get_global_rect() if hazard != null else Rect2()
	visible_scroll_rect = scroll.get_global_rect() if scroll != null else Rect2()
	_check("140 percent high-contrast legend can scroll the final amber caution row fully into view",
		hazard != null and scroll != null and scroll.get_v_scroll_bar().max_value > 0.0
		and hazard.get_theme_font_size("font_size") == 13
		and hazard_rect.position.y >= visible_scroll_rect.position.y - 0.5
		and hazard_rect.end.y <= visible_scroll_rect.end.y + 0.5
		and hazard_rect.end.y <= interaction_safe_bottom + 0.5)
	interaction_hud_fixture.queue_free()
	await get_tree().process_frame
	legend.apply_accessibility_preferences(1.0, false)
	await _wait_for_panel_fit(legend)
	var restored_panel: StyleBox = panel.get_theme_stylebox("panel") if panel != null else null
	var restored_focus := close_button.get_theme_stylebox("focus") as StyleBoxFlat if close_button != null else null
	_check("disabling high contrast restores the legend palette and original border widths",
		primary != null and _color_near(primary.get_theme_color("font_color"), InkUi.INK if ink_art_enabled else Color("d7bd82"))
		and ((restored_panel is StyleBoxTexture) if ink_art_enabled else
			(restored_panel is StyleBoxFlat and (restored_panel as StyleBoxFlat).get_border_width(SIDE_LEFT) == 1))
		and restored_focus != null
		and restored_focus.get_border_width(SIDE_LEFT) == (3 if ink_art_enabled else 1)
		and _color_near(restored_focus.border_color, Color("2f7367") if ink_art_enabled else Color(0.82, 0.72, 0.48, 1)))
	panel.hide()
	_check("closed panel stays inside the reference viewport", panel != null
		and panel.position.x >= 0.0 and panel.position.y >= 0.0
		and panel.position.x + panel.size.x <= reference_size.x
		and panel.position.y + panel.size.y <= reference_size.y)
	if toggle != null and close_button != null and panel != null:
		toggle.pressed.emit()
		_check("map help opens without using a global gameplay input", panel.visible
			and close_button.focus_mode != Control.FOCUS_NONE)
		close_button.pressed.emit()
		_check("closing map help returns to a keyboard-focusable entry point", not panel.visible
			and toggle.focus_mode != Control.FOCUS_NONE)
		toggle.pressed.emit()
		_check("legend reopens with the close control ready for keyboard dismissal",
			panel.visible and close_button.has_focus())

		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		escape.echo = false
		higher_modal_focus.grab_focus()
		cancel_probe.cancel_press_count = 0
		Input.parse_input_event(escape)
		await get_tree().process_frame
		_check("Escape follows focus into a higher modal while the legend remains open",
			panel.visible and higher_modal_focus.has_focus() and cancel_probe.cancel_press_count == 1)

		escape.pressed = false
		Input.parse_input_event(escape)
		await get_tree().process_frame
		var player_ui_scene := load("res://scenes/ui/player_rpg_ui.tscn") as PackedScene
		var player_ui := player_ui_scene.instantiate() as CanvasLayer if player_ui_scene != null else null
		_check("real PlayerRpgUi scene loads for the second-Escape pause regression", player_ui != null)
		if player_ui != null:
			add_child(player_ui)
			await get_tree().process_frame
		close_button.grab_focus()
		escape.pressed = true
		cancel_probe.cancel_press_count = 0
		Input.parse_input_event(escape)
		await get_tree().process_frame
		_check("Escape closes the legend, releases its focus, and does not open the game pause page",
			not panel.visible and not toggle.has_focus() and cancel_probe.cancel_press_count == 0
			and (player_ui == null or (not bool(player_ui.get("_modal_open"))
				and not get_tree().paused)))

		escape.pressed = false
		Input.parse_input_event(escape)
		await get_tree().process_frame
		cancel_probe.cancel_press_count = 0
		escape.pressed = true
		Input.parse_input_event(escape)
		await get_tree().process_frame
		_check("the next Escape reaches the real PlayerRpgUi and opens pause",
			not panel.visible and player_ui != null
			and bool(player_ui.get("_modal_open")) and str(player_ui.get("_current_page")) == "pause"
			and get_tree().paused)
		if player_ui != null:
			player_ui.call("_close_panel")
			player_ui.queue_free()
		escape.pressed = false
		Input.parse_input_event(escape)
		await get_tree().process_frame
	legend.queue_free()
	_finish()


func _color_near(actual: Color, expected: Color) -> bool:
	return absf(actual.r - expected.r) < 0.001 \
		and absf(actual.g - expected.g) < 0.001 \
		and absf(actual.b - expected.b) < 0.001


func _wait_for_panel_fit(legend: Node) -> void:
	for _frame in range(8):
		await get_tree().process_frame
		if not bool(legend.get("_panel_fit_pending")):
			return


func _finish() -> void:
	var result := "PASS" if failures.is_empty() else "FAIL"
	print("EXPLORATION_LEGEND_RESULT %s passed=%d failed=%d" % [result, passed, failures.size()])
	if failures.is_empty():
		get_tree().quit(0)
	else:
		get_tree().quit(1)
