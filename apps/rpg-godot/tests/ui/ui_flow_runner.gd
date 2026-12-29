extends Node
## Headless UI regression against the current Host/Save/NPS contracts.

class FakeInventory extends Node:
	signal equip_weapon(weapon: DataWeapon)
	signal use_item_requested(item: DataItem)
	var items: Array[ContentItem] = []

	func remove_item(item_name: String, quantity: int) -> void:
		for index in items.size():
			if items[index].item != null and items[index].item.resource_name == item_name:
				items[index].quantity -= quantity
				if items[index].quantity <= 0:
					items.remove_at(index)
				return


class FakeHealth extends HealthController:
	func _init() -> void:
		max_hp = 12

	func _ready() -> void:
		super._ready()
		hp = 8


class FakePlayer extends Node:
	var player_id := 1
	var inventory := FakeInventory.new()
	var health_controller := FakeHealth.new()
	var weapon: DataWeapon
	var mana := 40.0
	var max_mana := 80.0
	var stamina := 30.0
	var max_stamina := 60.0


class FakeWorld extends Node:
	var map_id := "frm_map_rural_village"
	var objective := "沿路收集柴捆，再回家交给三叔。"
	var context_reads := 0

	func get_frm_ui_context() -> Dictionary:
		context_reads += 1
		return {"map_id": map_id, "objective": objective}


class FakeConductor extends Node:
	var active := true


var passed := 0
var failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_run")


func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("UI_QA_PASS ", label)
	else:
		failures.append(label)
		push_error("UI_QA_FAIL " + label)


func _run() -> void:
	# The copy assertions below exercise the Chinese source strings; keep this
	# runner independent from the OS locale used by a clean test profile.
	TranslationServer.set_locale("zh_CN")
	SaveFileManager.test_save_file_path = "user://g07-g08-u3-f-ui-qa.tres"
	var save_path := SaveFileManager.get_save_file_path()
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	DataManager.reset_file_data()
	var owner: SaveFileManager = DataManager.get_file_data()
	owner.game_data = DataGame.new()
	owner.game_data.quest_state = {
		"quest-side": {"title": "记录中的支线", "summary": "沿着已记录的路线前进。", "status": "in_progress", "progress": {"current": 1, "target": 2}},
		"quest-done": {"title": "已完成的旧事", "status": "completed"},
		"mist_ferry_intro": {"status": "completed", "activation_id": "mist_ferry_entrance"},
		"frm.story.departure.completed": {"status": "completed", "activation_id": "unverified-test-only"},
		"quest-unknown": {"title": "未识别状态记录", "status": "future_status"}
	}
	var player_data := DataPlayer.new()
	player_data.hp = 8
	player_data.max_hp = 12
	player_data.experience = 73
	var sword := DataWeapon.new()
	sword.resource_name = "测试长剑"
	sword.power = 7
	var sword_stack := ContentItem.new()
	sword_stack.item = sword
	sword_stack.quantity = 1
	var seal := DataItem.new()
	seal.resource_name = "测试印记"
	var seal_stack := ContentItem.new()
	seal_stack.item = seal
	seal_stack.quantity = 2
	player_data.inventory = [sword_stack, seal_stack]
	owner.player_data[1] = player_data

	var world := FakeWorld.new()
	world.add_to_group(Const.GROUP.LEVEL)
	add_child(world)
	var player := FakePlayer.new()
	player.add_to_group(Const.GROUP.PLAYER)
	player.inventory.items = [sword_stack, seal_stack]
	var equip_listener := func(weapon: DataWeapon) -> void: player.weapon = weapon
	player.inventory.equip_weapon.connect(equip_listener)
	add_child(player)
	player.add_child(player.health_controller)
	player.add_child(player.inventory)

	var ui_scene: PackedScene = load("res://scenes/ui/player_rpg_ui.tscn")
	_check("reusable player UI scene loads", ui_scene != null)
	if ui_scene == null:
		_finish(save_path)
		return
	var ui: CanvasLayer = ui_scene.instantiate()
	world.add_child(ui)
	await get_tree().process_frame
	_check("desktop journal, title and settings fit 1280p and 1080p layouts",
		await _desktop_layout_bounds(ui))
	ui.call("refresh")
	_check("HUD reads live HP and saved experience", ui.find_child("HealthStatus", true, false).text == "生命  8 / 12"
		and ui.find_child("ExperienceStatus", true, false).text == "经验  73")
	ui.call("close_page")
	var hidden_inventory := ui.find_child("InventoryList", true, false) as ItemList
	var prior_item_copy := hidden_inventory.get_item_text(1)
	seal_stack.quantity = 3
	player.health_controller.hp = 7
	ui.call("_process", 1.0)
	_check("periodic field refresh updates live health without rebuilding the hidden inventory",
		hidden_inventory.get_item_text(1) == prior_item_copy
		and ui.find_child("HealthStatus", true, false).text == "生命  7 / 12")
	_check("opening inventory immediately reads changes made while the page was hidden",
		ui.call("open_page", "inventory") and hidden_inventory.get_item_text(1).contains("×3"))
	seal_stack.quantity = 4
	ui.call("_process", 1.0)
	_check("periodic refresh keeps the visible inventory current", hidden_inventory.get_item_text(1).contains("×4"))
	ui.call("close_page")
	seal_stack.quantity = 2
	player.health_controller.hp = 8
	ui.call("refresh")
	if OS.get_cmdline_user_args().has("measure_refresh"):
		var full_started := Time.get_ticks_usec()
		for _iteration in range(100):
			ui.call("refresh")
		var full_usec := Time.get_ticks_usec() - full_started
		var field_started := Time.get_ticks_usec()
		for _iteration in range(100):
			ui.call("_process", 1.0)
		print("UI_REFRESH_COST iterations=100 full_us=", full_usec, " field_us=", Time.get_ticks_usec() - field_started)
	world.context_reads = 0
	ui.call("_refresh_context_labels")
	_check("one context label update reads one consistent Host snapshot", world.context_reads == 1)
	_check("HUD shows the current Host map title and objective", ui.find_child("LocationStatus", true, false).text == "韩家村"
		and ui.find_child("ObjectiveStatus", true, false).text.contains("收集柴捆"))
	var default_interaction_hint := str(ui.find_child("InteractionHint", true, false).text)
	var default_interact_binding := str(ui.call("_action_binding", "interact"))
	var default_talk_binding := str(ui.call("_action_binding", "character_talk"))
	_check("interaction prompt starts with a usable instruction and current bindings",
		default_interaction_hint.contains(default_interact_binding.get_slice(" / ", 0))
		and default_interaction_hint.contains(default_talk_binding.get_slice(" / ", 0))
		and not default_interaction_hint.contains("   ·   "))
	_check("non-FRM scene does not fabricate local technique state",
		ui.find_child("TechniqueSummary", true, false).text.contains("当前场景没有可读取")
		and not ui.find_child("TechniqueSummary", true, false).text.contains("已学会"))
	_check("standard maps keep the compact top action bar and reserve no extra bottom row",
		ui.find_child("ActionBar", true, false).visible
		and not ui.find_child("QuickActions", true, false).visible)
	ui.call("set_interaction_prompt", "附近目标：守门人", "E 互动 · Q 对话")
	var resolved_action_copy := "E 互动 · Q 对话"
	_check("level-owned interaction text appears without firing the action", ui.find_child("InteractionHint", true, false).text.contains("守门人")
		and ui.find_child("InteractionHint", true, false).text.contains(resolved_action_copy))
	var frm_hud_probe := Control.new()
	frm_hud_probe.name = "FRMWorldHUD"
	world.add_child(frm_hud_probe)
	ui.call("_sync_world_hud_visibility")
	_check("FRM HUD avoids duplicate controls and keeps the journey menu in a compact lower strip",
		not ui.find_child("StatusPanel", true, false).visible
		and not ui.find_child("ActionBar", true, false).visible
		and not ui.find_child("ControlsHint", true, false).visible
		and not ui.find_child("TechniqueFeedback", true, false).visible
		and not ui.find_child("QuickActions", true, false).visible
		and ui.find_child("ValleyMenuButton", true, false).visible
		and (ui.find_child("InteractionPanel", true, false) as Control).offset_top >= -72
		and (ui.find_child("InteractionPanel", true, false) as Control).offset_top <= -42)
	var journey_menu := ui.find_child("ValleyMenuButton", true, false) as Button
	if journey_menu != null:
		journey_menu.pressed.emit()
	var help_tab := ui.find_child("Tab_help", true, false) as Button
	if help_tab != null:
		help_tab.pressed.emit()
	_check("FRM journey menu opens help with keyboard focus",
		journey_menu != null and help_tab != null and get_tree().paused
		and ui.find_child("PageTitle", true, false).text == "操作说明"
		and get_viewport().gui_get_focus_owner() != null)
	ui.call("close_page")
	frm_hud_probe.free()
	ui.call("_sync_world_hud_visibility")
	ui.call("clear_interaction_prompt")
	_check("context labels remain neutral when the level has no objective", _objective_empty_state(ui, world))
	world.objective = "沿路收集柴捆，再回家交给三叔。"
	ui.call("set_objective_hint", world.objective)

	_check("unknown page id is safely rejected", not ui.call("open_page", "unknown") and not get_tree().paused)
	_check("field journal opens on the inventory with keyboard focus", ui.call("open_page", "inventory") and get_tree().paused
		and get_viewport().gui_get_focus_owner() != null)
	var inventory_list := ui.find_child("InventoryList", true, false) as ItemList
	var inventory_search := ui.find_child("InventorySearch", true, false) as LineEdit
	var inventory_filter := ui.find_child("InventoryCategory", true, false) as OptionButton
	_check("inventory starts from both live Host stacks", inventory_list != null and inventory_list.item_count == 2)
	_check("search narrows the actual item list", _filter_inventory(ui, inventory_filter, inventory_search, 0, "印记") and inventory_list.item_count == 1)
	_check("weapon filter excludes non-weapons", _filter_inventory(ui, inventory_filter, inventory_search, 1, "") and inventory_list.item_count == 1)
	_check("other-items filter excludes weapons", _filter_inventory(ui, inventory_filter, inventory_search, 2, "") and inventory_list.item_count == 1
		and inventory_list.get_item_text(0).contains("测试印记"))
	_check("no-match search explains how to recover", _filter_inventory(ui, inventory_filter, inventory_search, 2, "不存在")
		and ui.find_child("InventoryEmpty", true, false).visible
		and ui.find_child("InventoryEmpty", true, false).text.contains("清除搜索"))
	_check("weapon detail uses the real attack value", _filter_inventory(ui, inventory_filter, inventory_search, 1, "")
		and _select_inventory_item(ui, inventory_list, 0)
		and ui.find_child("ItemDetail", true, false).text.contains("攻击力：7"))
	var equip_button := ui.find_child("EquipButton", true, false) as Button
	_check("equip enables only for a selected live weapon", equip_button != null and not equip_button.disabled)
	if equip_button != null:
		equip_button.pressed.emit()
	_check("equipment uses the current Inventory signal and changes no Host reward data", player.weapon == sword
		and owner.player_data[1].experience == 73 and owner.game_data.quest_state.has("quest-side")
		and owner.player_data[1].inventory.size() == 2)
	_check("equipped state is shown and action disabled", equip_button != null and equip_button.disabled and equip_button.text == "已装备")
	var spear := DataWeapon.new()
	spear.resource_name = "测试长枪"
	spear.power = 11
	var spear_stack := ContentItem.new()
	spear_stack.item = spear
	spear_stack.quantity = 1
	player.inventory.items.append(spear_stack)
	player_data.inventory.append(spear_stack)
	ui.call("refresh")
	var spear_row := -1
	for row_index in inventory_list.item_count:
		if inventory_list.get_item_text(row_index).contains("测试长枪"):
			spear_row = row_index
			break
	_check("alternate weapon explains the live equipped weapon and projected attack change", spear_row >= 0
		and _select_inventory_item(ui, inventory_list, spear_row)
		and ui.find_child("ItemDetail", true, false).text.contains("当前武器：测试长剑（攻击力 7）")
		and ui.find_child("ItemDetail", true, false).text.contains("装备后攻击力：11（攻击力 +4）")
		and equip_button != null and not equip_button.disabled)
	if equip_button != null:
		equip_button.pressed.emit()
	var growth_summary := str(ui.find_child("GrowthSummary", true, false).text)
	var ui_message := str(ui.find_child("StatusMessage", true, false).text)
	_check("equipping reports the change and refreshes the live status page", player.weapon == spear
		and equip_button != null and equip_button.disabled and equip_button.text == "已装备"
		and ui_message.contains("已装备：测试长枪") and growth_summary.contains("测试长枪") and growth_summary.contains("攻击力：11"))
	_check("switching back explains the lower attack value before equipping", _select_inventory_item(ui, inventory_list, 0)
		and ui.find_child("ItemDetail", true, false).text.contains("装备后攻击力：7（攻击力 -4）"))
	if equip_button != null:
		equip_button.pressed.emit()
	_check("equipment selection can switch back and restores the live status value", player.weapon == sword
		and str(ui.find_child("GrowthSummary", true, false).text).contains("攻击力：7"))
	_check("unavailable equipment receiver can be selected for its disabled-state check",
		_select_inventory_item(ui, inventory_list, spear_row) and player.inventory.equip_weapon.is_connected(equip_listener))
	player.inventory.equip_weapon.disconnect(equip_listener)
	ui.call("refresh")
	_check("weapon with no live equipment receiver explains the unavailable action",
		equip_button != null and equip_button.disabled and equip_button.text == "暂不可装备"
		and ui.find_child("ItemDetail", true, false).text.contains("装备接口暂不可用"))
	ui.call("_equip_selected")
	_check("unavailable equipment receiver does not claim that the weapon was equipped",
		player.weapon == sword and not ui.find_child("StatusMessage", true, false).text.contains("已装备"))
	player.inventory.equip_weapon.connect(equip_listener)
	player.remove_from_group(Const.GROUP.PLAYER)
	ui.call("_render_selected_item")
	_check("selected weapon explains that no player is available and disables equip",
		equip_button != null and equip_button.disabled and equip_button.text == "角色不可用"
		and ui.find_child("ItemDetail", true, false).text.contains("当前没有可装备的角色"))
	ui.call("_equip_selected")
	_check("missing-player equip attempt preserves weapon and explains that state was unchanged",
		player.weapon == sword and str(ui.find_child("StatusMessage", true, false).text) == "当前没有可装备的角色；物品状态未更改。")
	player.add_to_group(Const.GROUP.PLAYER)
	ui.call("refresh")
	_check("empty inventory has a distinct teaching state", _empty_inventory_state(ui, inventory_filter, inventory_search, inventory_list, player, player_data))
	var buns := load("res://resources/gameplay/frm/frm_item_steamed_buns.tres") as DataItem
	var buns_stack := ContentItem.new()
	buns_stack.item = buns
	buns_stack.quantity = 2
	_check("steamed buns resource declares a bounded, readable health-use effect", buns != null
		and buns.health_restore == 5 and buns.description.contains("恢复 5 点生命"))
	player.inventory.items = [sword_stack, spear_stack, seal_stack, buns_stack]
	player_data.inventory = [sword_stack, spear_stack, seal_stack, buns_stack]
	ui.call("refresh")
	_check("healing items stay unavailable until the Host connects a use handler",
		_filter_inventory(ui, inventory_filter, inventory_search, 2, "蒸饼")
		and _select_inventory_item(ui, inventory_list, 0)
		and ui.find_child("ItemDetail", true, false).text.contains("恢复生命：5")
		and equip_button.disabled and equip_button.text == "暂不可使用")
	var bun_use_listener := func(item: DataItem) -> void:
		if item == buns and player.health_controller.hp < player.health_controller.max_hp:
			player.health_controller.hp = mini(player.health_controller.max_hp, player.health_controller.hp + item.health_restore)
			player.inventory.remove_item(item.resource_name, 1)
	player.inventory.use_item_requested.connect(bun_use_listener)
	player.health_controller.hp = 6
	ui.call("_render_selected_item")
	_check("injured character can use the Host-handled steamed-bun action",
		not equip_button.disabled and equip_button.text == "食用")
	if equip_button != null:
		equip_button.pressed.emit()
	_check("using one bun restores five HP and consumes exactly one item",
		player.health_controller.hp == 11 and buns_stack.quantity == 1
		and ui.find_child("StatusMessage", true, false).text.contains("恢复 5 点生命"))
	player.health_controller.hp = player.health_controller.max_hp
	ui.call("_render_selected_item")
	_check("full health disables the use action without consuming the remaining bun",
		equip_button.disabled and equip_button.text == "生命已满" and buns_stack.quantity == 1)
	if equip_button != null:
		equip_button.pressed.emit()
	_check("full-health activation leaves the item and HP unchanged",
		player.health_controller.hp == player.health_controller.max_hp and buns_stack.quantity == 1)
	var inventory_scene := load("res://components/inventory.tscn") as PackedScene
	var native_inventory := inventory_scene.instantiate() as Inventory if inventory_scene != null else null
	var native_use_requests: Array[DataItem] = []
	var native_scroll_position_before := 0.0
	if native_inventory != null:
		add_child(native_inventory)
		await get_tree().process_frame
		var native_buns_stack := ContentItem.new()
		native_buns_stack.item = buns
		native_buns_stack.quantity = 2
		var native_sword_stack := ContentItem.new()
		native_sword_stack.item = sword
		native_sword_stack.quantity = 1
		var native_stacks: Array[ContentItem] = []
		for _index in range(120):
			var extra_sword_stack := ContentItem.new()
			extra_sword_stack.item = sword
			extra_sword_stack.quantity = 1
			native_stacks.append(extra_sword_stack)
		native_stacks.append(native_buns_stack)
		native_stacks.append(native_sword_stack)
		native_inventory.items = native_stacks
		native_inventory.use_item_requested.connect(func(item: DataItem) -> void:
			native_use_requests.append(item)
			native_inventory.remove_item_resource(item, 1)
		)
		native_inventory.toggle_inventory()
		var native_scrollbar := native_inventory.item_list.get_v_scroll_bar()
		native_scrollbar.value = maxf(native_scrollbar.min_value, native_scrollbar.max_value - native_scrollbar.page)
		native_scroll_position_before = native_scrollbar.value
		native_inventory.item_list.select(120)
		native_inventory.item_list.item_activated.emit(120)
	_check("native inventory activation sends healing items through the Host request signal",
		native_inventory != null and native_use_requests == [buns]
		and native_inventory.items.size() == 122 and native_inventory.items[120].quantity == 1)
	_check("native inventory refreshes the visible stack after a synchronous use request",
		native_inventory != null and native_inventory.item_list.item_count == 122
		and native_inventory.item_list.get_item_text(120).contains("x1")
		and native_inventory.item_list.is_selected(120)
		and native_scroll_position_before > 0.0
		and absf(native_inventory.item_list.get_v_scroll_bar().value - native_scroll_position_before) <= 0.1)
	var native_equip_requests: Array[DataWeapon] = []
	if native_inventory != null:
		native_inventory.equip_weapon.connect(func(weapon: DataWeapon) -> void:
			native_equip_requests.append(weapon)
		)
		native_inventory.item_list.select(121)
		native_inventory.item_list.item_activated.emit(121)
	_check("native weapon activation equips without rebuilding or clearing the selected row",
		native_inventory != null and native_equip_requests == [sword]
		and native_inventory.item_list.item_count == 122 and native_inventory.item_list.is_selected(121))
	if native_inventory != null:
		native_inventory.item_list.item_activated.emit(-1)
		_check("native inventory activation ignores invalid row indices",
			native_use_requests.size() == 1 and native_equip_requests.size() == 1)
		if native_inventory.is_open:
			native_inventory.toggle_inventory()
		native_inventory.queue_free()
	player.inventory.use_item_requested.disconnect(bun_use_listener)
	player.health_controller.hp = 8
	player.inventory.items = [sword_stack, spear_stack, seal_stack]
	player_data.inventory = [sword_stack, spear_stack, seal_stack]
	ui.call("refresh")

	_check("quest journal shows Host statuses and provided copy", ui.call("open_page", "quests")
		and ui.find_child("QuestRows", true, false).item_count == 4
		and _quest_list_has(ui.find_child("QuestRows", true, false) as ItemList, "记录中的支线", "进行中"))
	_check("story receipts are filtered without hiding mist-ferry task", _quest_list_has(ui.find_child("QuestRows", true, false) as ItemList, "雾津初遇", "已完成")
		and not _quest_list_has(ui.find_child("QuestRows", true, false) as ItemList, "frm.story", ""))
	_check("status filter isolates active host record", _filter_quests(ui, 1, "")
		and (ui.find_child("QuestRows", true, false) as ItemList).item_count == 1
		and ui.find_child("QuestCount", true, false).text == "委托 1/4")
	_check("quest detail reads recorded progress only", _select_quest(ui, 0)
		and ui.find_child("QuestTitle", true, false).text == "记录中的支线"
		and ui.find_child("QuestProgress", true, false).text == "记录进度  1 / 2")
	_check("search and status filter produce a recoverable no-match state", _filter_quests(ui, 2, "不存在")
		and ui.find_child("QuestEmpty", true, false).visible
		and ui.find_child("QuestEmpty", true, false).text.contains("清除搜索")
		and ui.find_child("QuestDetail", true, false).text.contains("切换状态筛选或清除搜索"))
	_check("unknown host status is labeled without inventing its meaning", _filter_quests(ui, 0, "")
		and _quest_list_has(ui.find_child("QuestRows", true, false) as ItemList, "未识别状态记录", "状态待同步"))
	_check("empty quest journal distinguishes no records from filtered results", _empty_quest_state(ui, owner))

	var story_page_opened: bool = ui.call("open_page", "story")
	var story_departure := ui.find_child("ReplayDepartureButton", true, false) as Button
	var story_admission := ui.find_child("ReplayAdmissionButton", true, false) as Button
	var story_bottle_sealed := ui.find_child("ReplayBottleSealedButton", true, false) as Button
	var story_li_stream := ui.find_child("ReplayLiStreamAidButton", true, false) as Button
	var story_bottle_green := ui.find_child("ReplayBottleGreenLiquidButton", true, false) as Button
	var story_mo_aftermath := ui.find_child("ReplayMoTransferAftermathButton", true, false) as Button
	if story_li_stream != null:
		story_li_stream.grab_focus()
	var story_detail := ui.find_child("StoryDetail", true, false) as Label
	var story_page_copy_ok := story_page_opened and story_departure != null and story_admission != null \
		and story_bottle_sealed != null and story_li_stream != null and story_bottle_green != null and story_mo_aftermath != null \
		and story_detail != null and story_detail.text.contains("CH0020") and story_departure.disabled
	_check("story page lists the approved opening and U3 source events", story_page_copy_ok)
	if not story_page_copy_ok:
		print("UI_STORY_COPY_PROBE locale=", TranslationServer.get_locale(),
			" opened=", story_page_opened,
			" buttons=", [story_departure != null, story_admission != null, story_bottle_sealed != null,
				story_li_stream != null, story_bottle_green != null, story_mo_aftermath != null],
			" li_detail=", story_detail.text if story_detail != null else "<missing>",
			" departure_disabled=", story_departure.disabled if story_departure != null else false)
	var replay_events: Array[String] = []
	ui.story_replay_requested.connect(func(event_id: String) -> void: replay_events.append(event_id))
	ui.call("_request_story_replay", "frm_event_departure_from_home")
	_check("uncommitted story cannot emit a replay request", replay_events.is_empty())
	ui.call("_request_story_replay", "frm_event_li_stream_aid")
	_check("uncommitted U3 story cannot emit a replay request", replay_events.is_empty())
	# The intentionally forged quest-only fixture proves a story flag is not a
	# receipt. Remove it before committing through the real approved Host path.
	owner.game_data.quest_state.erase("frm.story.departure.completed")
	_check("only a valid committed Host receipt unlocks read-only replay", _commit_departure(owner)
		and _story_replay_available(ui, "ReplayDepartureButton"))
	var quest_snapshot: Dictionary = owner.game_data.quest_state.duplicate(true)
	var xp_snapshot := owner.player_data[1].experience
	(ui.find_child("ReplayDepartureButton", true, false) as Button).pressed.emit()
	_check("replay button emits only its mounted Host event ID", replay_events == ["frm_event_departure_from_home"])
	_check("read-only replay request does not rewrite quest or XP state", owner.game_data.quest_state == quest_snapshot
		and owner.player_data[1].experience == xp_snapshot)
	_check("valid U3 Host receipt unlocks a source event replay", _commit_story_event(owner, "frm_event_li_stream_aid")
		and _story_replay_available(ui, "ReplayLiStreamAidButton"))
	var u3_quest_snapshot: Dictionary = owner.game_data.quest_state.duplicate(true)
	var u3_xp_snapshot := owner.player_data[1].experience
	(ui.find_child("ReplayLiStreamAidButton", true, false) as Button).pressed.emit()
	_check("U3 replay emits the exact event and stays read-only", replay_events == ["frm_event_departure_from_home", "frm_event_li_stream_aid"]
		and owner.game_data.quest_state == u3_quest_snapshot and owner.player_data[1].experience == u3_xp_snapshot)

	var ui_campaign := FRMCampaignState.new()
	ui_campaign.name = "FRMCampaignState"
	world.add_child(ui_campaign)
	ui_campaign.set_flag("frm_wind_art_training_completed")
	ui_campaign.set_flag("frm_wind_art_unlocked")
	ui_campaign.set_flag("frm_luo_yan_step_unlocked")
	ui_campaign.set_flag("frm_fireball_unlocked")
	ui_campaign.set_flag("frm_mo_confession_heard")
	ui_campaign.set_chapter("u4_frm_gc_caixia_conflict")
	ui_campaign.set_protagonist_age_range(18, 18)
	ui_campaign.set_changchun_gong_layer(8)
	_check("growth view reports exact Host values without a fabricated level", ui.call("open_page", "growth")
		and ui.find_child("GrowthSummary", true, false).text.contains("累计经验\n73")
		and ui.find_child("GrowthSummary", true, false).text.contains("测试长剑")
		and ui.find_child("GrowthSummary", true, false).text.contains("攻击力：7")
		and not ui.find_child("GrowthSummary", true, false).text.contains("等级"))
	_check("growth view shows the current Host-backed CH≤0099 chapter, age, and cultivation layer",
		ui.find_child("CultivationStageSummary", true, false).text == "修炼进度 · 七玄门篇 · 年龄 18 · 长春功第8层")
	var health_meter := ui.find_child("HealthMeter", true, false) as ProgressBar
	var mana_meter := ui.find_child("ManaMeter", true, false) as ProgressBar
	var stamina_meter := ui.find_child("StaminaMeter", true, false) as ProgressBar
	_check("growth meters read the live Host health, mana, and stamina values", health_meter != null and mana_meter != null and stamina_meter != null
		and is_equal_approx(health_meter.max_value, 12.0) and is_equal_approx(health_meter.value, 8.0)
		and is_equal_approx(mana_meter.max_value, 80.0) and is_equal_approx(mana_meter.value, 40.0)
		and is_equal_approx(stamina_meter.max_value, 60.0) and is_equal_approx(stamina_meter.value, 30.0)
		and ui.find_child("ManaValue", true, false).text == "40 / 80"
		and ui.find_child("StaminaValue", true, false).text == "30 / 60")
	_check("technique panel reflects only the local CH≤99 unlock flags",
		ui.find_child("TechniqueSummary", true, false).text.contains("御风诀：已学会")
		and ui.find_child("TechniqueSummary", true, false).text.contains("罗烟步：已学会")
		and ui.find_child("TechniqueSummary", true, false).text.contains("火弹：已学会")
		and ui.find_child("TechniqueSummary", true, false).text.contains("W 御风诀：已学会 · 开启后提速并持续耗灵")
		and ui.find_child("TechniqueSummary", true, false).text.contains("R 罗烟步：已学会 · 碰撞安全短跃，消耗体力")
		and ui.find_child("TechniqueSummary", true, false).text.contains("F 火弹：已学会 · 近身施放并命中目标，消耗灵力"))
	ui_campaign.free()
	var help_page_opened: bool = ui.call("open_page", "help")
	var help_rows := ui.find_child("HelpRows", true, false) as VBoxContainer
	var help_run := ui.find_child("HelpBinding_run", true, false) as Label
	var help_zoom := ui.find_child("HelpBinding_zoom", true, false) as Label
	var help_first_binding := ui.find_child("HelpBinding_move", true, false) as Label
	var help_technique_copy := ui.find_child("HelpBinding_techniques", true, false) as Label
	var help_technique_title := help_technique_copy.get_parent().get_child(0) as Label if help_technique_copy != null else null
	var help_layout_ok := help_page_opened and help_rows != null and help_rows.get_child_count() >= 15 \
		and ui.find_child("HelpScroll", true, false) is ScrollContainer \
		and ui.find_child("HelpPageUpButton", true, false) is Button \
		and ui.find_child("HelpPageDownButton", true, false) is Button \
		and help_run != null and help_run.text.contains("Shift") and help_zoom != null and help_zoom.text.contains("[") \
		and help_first_binding != null and help_first_binding.text.contains("↑")
	_check("help page describes current bindings and menu focus", help_layout_ok)
	var help_technique_copy_ok := help_technique_title != null and help_technique_title.text == "功法状态" \
		and help_technique_copy != null and help_technique_copy.text.contains("W 御风诀") \
		and help_technique_copy.text.contains("R 罗烟步") and help_technique_copy.text.contains("章节记录未载入") \
		and help_technique_copy.text.contains("耗灵力") and help_technique_copy.text.contains("耗体力") \
		and help_technique_copy.text.contains("F 火弹（章节记录未载入 · 近身命中 · 耗灵力）")
	_check("help explains W/R/F costs and marks an unreadable chapter record accurately", help_technique_copy_ok)
	if not help_layout_ok or not help_technique_copy_ok:
		print("UI_HELP_COPY_PROBE locale=", TranslationServer.get_locale(),
			" opened=", help_page_opened, " count=", help_rows.get_child_count() if help_rows != null else -1,
			" run=", help_run.text if help_run != null else "<missing>",
			" zoom=", help_zoom.text if help_zoom != null else "<missing>",
			" first=", help_first_binding.text if help_first_binding != null else "<missing>",
			" technique_title=", help_technique_title.text if help_technique_title != null else "<missing>",
			" technique_copy=", help_technique_copy.text if help_technique_copy != null else "<missing>")
	_check("help controls have readable focus and current title", ui.find_child("PageTitle", true, false).text == "操作说明"
		and (ui.find_child("Tab_help", true, false) as Button).button_pressed)

	# SaveFileManager asks Globals for the active Level during writes; this focused
	# UI fixture has already covered its group-backed world context, so detach it
	# before exercising DataManager persistence without constructing a full map.
	world.remove_from_group(Const.GROUP.LEVEL)
	_check("field journal fits compact and desktop viewports", await _responsive_bounds(ui))
	_check("pause UI does not take over an active NPS presentation", await _nps_pause_guard(ui))
	_check("pause UI opens after the external presentation releases pause", ui.call("open_page", "pause") and get_tree().paused)
	_check("pause page reflects the single-slot save already created by Host receipt commits",
		str(ui.find_child("SaveSlotStatus", true, false).text) == SaveFileManager.get_save_slot_status_copy())
	_check("failed save explains recovery and keeps the game paused", _save_failure_keeps_pause(ui))
	_check("save button persists through DataManager", _save_and_verify(ui, owner, player_data))
	_check("resume closes the panel and unpauses", _resume(ui) and not get_tree().paused)
	_check("pause page can reopen before entering settings", ui.call("open_page", "pause") and get_tree().paused)
	var settings_button := ui.find_child("SettingsButton", true, false) as Button
	var settings_quest_snapshot: Dictionary = owner.game_data.quest_state.duplicate(true)
	var settings_xp_snapshot := owner.player_data[1].experience
	var settings_controls_work := false
	if settings_button != null:
		settings_controls_work = await _open_and_close_settings(ui, settings_button)
	_check("settings action exposes text scale and contrast while reusing sound/language controls",
		settings_controls_work)
	_check("accessibility preferences stay outside Host quest and player progress",
		owner.game_data.quest_state == settings_quest_snapshot and owner.player_data[1].experience == settings_xp_snapshot)
	_check("settings exit releases the pause it inherited", not get_tree().paused)
	_check("closing gameplay settings does not leave focus on the hidden pause panel",
		get_viewport().gui_get_focus_owner() == null)
	_check("title settings restores its invoking focus and can reopen", await _title_settings_focus())

	_check("optional local Agent remains unavailable until Host context arrives", (ui.find_child("Tab_agent", true, false) as Button).disabled
		and not ui.call("open_page", "agent"))
	var agent_requests: Array[String] = []
	ui.agent_request_submitted.connect(func(text: String) -> void: agent_requests.append(text))
	ui.call("set_agent_context_available", true, 6)
	_check("current scoped context enables opt-in without changing world state", not (ui.find_child("Tab_agent", true, false) as Button).disabled
		and ui.call("open_page", "agent"))
	var opt_in := ui.find_child("LocalAgentOptIn", true, false) as CheckButton
	ui.call("_on_agent_opt_in_toggled", true)
	var agent_input := ui.find_child("LocalAgentInput", true, false) as LineEdit
	agent_input.text = "请讲讲眼前的安排"
	ui.call("_submit_agent_request")
	_check("opt-in submits only player text and clears the input", agent_requests == ["请讲讲眼前的安排"] and agent_input.text.is_empty())
	ui.call("set_agent_context_available", false)
	_check("leaving the Host context revokes consent and closes the page", not opt_in.button_pressed and not get_tree().paused
		and (ui.find_child("Tab_agent", true, false) as Button).disabled)

	var inventory_fixture := player.inventory
	ui.queue_free()
	player.queue_free()
	world.queue_free()
	await get_tree().process_frame
	_check("player teardown releases its inventory fixture", not is_instance_valid(inventory_fixture))
	_finish(save_path)


func _objective_empty_state(ui: CanvasLayer, world: FakeWorld) -> bool:
	world.objective = ""
	ui.call("set_objective_hint", "")
	var status := str(ui.find_child("ObjectiveStatus", true, false).text)
	var pause := str(ui.find_child("PauseSummary", true, false).text)
	return status.contains("尚无额外提示") and pause.contains("尚无额外提示")


func _filter_inventory(ui: CanvasLayer, filter: OptionButton, search: LineEdit, category: int, query: String) -> bool:
	filter.select(category)
	search.text = query
	ui.call("_on_inventory_filter_changed", category)
	return true


func _select_inventory_item(ui: CanvasLayer, list: ItemList, index: int) -> bool:
	if list == null or index < 0 or index >= list.item_count:
		return false
	list.select(index)
	ui.call("_on_inventory_item_selected", index)
	return true


func _empty_inventory_state(ui: CanvasLayer, filter: OptionButton, search: LineEdit, list: ItemList,
		player: FakePlayer, data: DataPlayer) -> bool:
	player.inventory.items.clear()
	data.inventory.clear()
	filter.select(0)
	search.clear()
	ui.call("refresh")
	return (list.item_count == 0 and ui.find_child("InventoryEmpty", true, false).visible
		and ui.find_child("InventoryEmpty", true, false).text.contains("背包为空"))


func _quest_list_has(list: ItemList, title_fragment: String, status_fragment: String) -> bool:
	if list == null:
		return false
	for index in list.item_count:
		var copy := list.get_item_text(index)
		if copy.contains(title_fragment) and (status_fragment.is_empty() or copy.contains(status_fragment)):
			return true
	return false


func _filter_quests(ui: CanvasLayer, filter_index: int, query: String) -> bool:
	var filter := ui.find_child("QuestStatusFilter", true, false) as OptionButton
	var search := ui.find_child("QuestSearch", true, false) as LineEdit
	if filter == null or search == null:
		return false
	filter.select(filter_index)
	search.text = query
	ui.call("_on_quest_filter_changed", filter_index)
	return true


func _select_quest(ui: CanvasLayer, index: int) -> bool:
	var list := ui.find_child("QuestRows", true, false) as ItemList
	if list == null or index < 0 or index >= list.item_count:
		return false
	list.select(index)
	ui.call("_on_quest_item_selected", index)
	return true


func _empty_quest_state(ui: CanvasLayer, owner: SaveFileManager) -> bool:
	var original: Dictionary = owner.game_data.quest_state.duplicate(true)
	owner.game_data.quest_state.clear()
	ui.call("refresh")
	var visible := bool(ui.find_child("QuestEmpty", true, false).visible)
	var copy := str(ui.find_child("QuestEmpty", true, false).text)
	var detail := str(ui.find_child("QuestDetail", true, false).text)
	owner.game_data.quest_state = original
	ui.call("refresh")
	return (visible and copy.contains("尚无已记录任务") and not copy.contains("当前筛选")
		and detail.contains("主线目标在右侧")
		and not detail.contains("任务说明会显示在这里"))


func _commit_departure(owner: SaveFileManager) -> bool:
	return _commit_story_event(owner, "frm_event_departure_from_home")


func _commit_story_event(owner: SaveFileManager, event_id: String) -> bool:
	var definition := NPSApprovedEventCatalog.get_definition(event_id)
	var ledger := NPSOutcomeLedger.new(owner)
	var activation_id := event_id
	var started := ledger.begin_activation(activation_id, definition["event_id"],
		definition["skip_policy"], definition["allowed_effects"], definition["mandatory"], definition["business_plan"])
	var committed := ledger.resolve_activation(activation_id, "skip")
	if started.get("code") != "created" or committed.get("code") != "committed":
		push_error("UI_QA_REPLAY_SETUP started=%s committed=%s" % [started.get("code"), committed.get("code")])
	return started.get("code") == "created" and committed.get("code") == "committed"


func _story_replay_available(ui: CanvasLayer, button_name: String) -> bool:
	ui.call("refresh")
	var button := ui.find_child(button_name, true, false) as Button
	if button == null or button.disabled:
		return false
	var row := button.get_parent()
	for child: Node in row.get_children():
		if child is Label and str(child.name).begins_with("ReplayStatus_"):
			return (child as Label).text == "已记录"
	return false


func _responsive_bounds(ui: CanvasLayer) -> bool:
	var viewport := get_viewport()
	var original_size: Vector2i = viewport.size
	var panel := ui.find_child("JournalPanel", true, false) as Control
	var compact := Vector2i(640, 360)
	viewport.size = compact
	await get_tree().process_frame
	await get_tree().process_frame
	ui.call("_layout_modal")
	await get_tree().process_frame
	var rect := panel.get_global_rect()
	var page := ui.find_child("PageContainer", true, false) as Control
	var page_rect := page.get_global_rect()
	var columns_fit := true
	for name: String in ["InventoryListColumn", "ItemDetailsPanel", "QuestListColumn", "QuestDetailsPanel"]:
		var column := ui.find_child(name, true, false) as Control
		var column_rect := column.get_global_rect()
		columns_fit = (columns_fit and column_rect.position.x >= page_rect.position.x - 1.0
			and column_rect.end.x <= page_rect.end.x + 1.0)
	ui.call("open_page", "story")
	await get_tree().process_frame
	var story_scroll := ui.find_child("StoryReplayScroll", true, false) as ScrollContainer
	var story_detail := ui.find_child("StoryDetail", true, false) as Control
	var story_page_rect := page.get_global_rect()
	var story_scroll_rect := story_scroll.get_global_rect()
	var story_detail_rect := story_detail.get_global_rect()
	var story_bounds_fit := (story_scroll_rect.position.y >= story_page_rect.position.y - 1.0
		and story_scroll_rect.end.y <= story_page_rect.end.y + 1.0
		and story_detail_rect.end.y <= story_page_rect.end.y + 1.0
		and story_scroll.get_v_scroll_bar().max_value > 0.0)
	var old_scale := float(ui.get("_ui_text_scale"))
	var old_contrast := bool(ui.get("_high_contrast_ui"))
	ui.call("apply_accessibility_preferences", 1.4, true)
	var world := ui.get_parent()
	var frm_hud_probe := Control.new()
	frm_hud_probe.name = "FRMWorldHUD"
	world.add_child(frm_hud_probe)
	ui.call("_sync_world_hud_visibility")
	await get_tree().process_frame
	var interaction_panel := ui.find_child("InteractionPanel", true, false) as Control
	var quick_actions := ui.find_child("QuickActions", true, false) as Control
	var valley_menu := ui.find_child("ValleyMenuButton", true, false) as Control
	var strip_rect := interaction_panel.get_global_rect()
	var menu_rect := valley_menu.get_global_rect()
	var compact_frm_strip_fit := (strip_rect.position.x >= -1.0 and strip_rect.position.y >= -1.0
		and strip_rect.end.x <= float(compact.x) + 1.0 and strip_rect.end.y <= float(compact.y) + 1.0
		and strip_rect.size.y <= 84.0
		and not quick_actions.is_visible_in_tree() and valley_menu.is_visible_in_tree()
		and menu_rect.position.x >= strip_rect.position.x - 1.0
		and menu_rect.position.y >= strip_rect.position.y - 1.0
		and menu_rect.end.x <= strip_rect.end.x + 1.0
		and menu_rect.end.y <= strip_rect.end.y + 1.0)
	frm_hud_probe.free()
	ui.call("_sync_world_hud_visibility")
	ui.call("apply_accessibility_preferences", old_scale, old_contrast)
	var compact_size: Vector2 = ui.call("_panel_size_for", Vector2(compact))
	var desktop_size: Vector2 = ui.call("_panel_size_for", Vector2(1280, 720))
	var valid := (compact_size.x <= compact.x - 24 and compact_size.y <= compact.y - 24
		and desktop_size == Vector2(960, 600)
		and rect.position.x >= -1 and rect.position.y >= -1
		and rect.end.x <= float(compact.x) + 1 and rect.end.y <= float(compact.y) + 1
		and rect.size.x <= compact.x - 24 and rect.size.y <= compact.y - 24
		and columns_fit and story_bounds_fit and compact_frm_strip_fit)
	if not valid:
		print("UI_COMPACT_BOUNDS panel=", rect, " page=", page_rect, " columns=", columns_fit,
			" story=", story_bounds_fit, " strip=", compact_frm_strip_fit,
			" strip_rect=", strip_rect, " menu_rect=", menu_rect)
	viewport.size = original_size
	await get_tree().process_frame
	ui.call("_layout_modal")
	return valid


func _desktop_layout_bounds(ui: CanvasLayer) -> bool:
	var viewport := get_viewport()
	var window := get_window()
	var original_window_size: Vector2i = window.size
	var old_scale := float(ui.get("_ui_text_scale"))
	var old_contrast := bool(ui.get("_high_contrast_ui"))
	var previous_prefs: UserPrefs = Globals.user_prefs
	var desktop_prefs: UserPrefs = previous_prefs.duplicate(true) as UserPrefs if previous_prefs != null else null
	if desktop_prefs != null:
		desktop_prefs.ui_text_scale = 1.4
		desktop_prefs.high_contrast_ui = true
		Globals.user_prefs = desktop_prefs
	ui.call("close_page")
	await get_tree().process_frame
	ui.call("apply_accessibility_preferences", 1.4, true)
	var all_bounds_ok := true
	for physical_size: Vector2i in [Vector2i(1024, 576), Vector2i(1280, 720), Vector2i(1920, 1080)]:
		window.size = physical_size
		await get_tree().process_frame
		var logical_size: Vector2 = viewport.get_visible_rect().size
		_check("game window accepts %dx%d size" % [physical_size.x, physical_size.y], window.size == physical_size)
		ui.call("_layout_modal")
		for page_id: String in ["inventory", "quests", "story", "pause"]:
			ui.call("open_page", page_id)
			await get_tree().process_frame
			await get_tree().process_frame
			var panel := ui.find_child("JournalPanel", true, false) as Control
			var rect := panel.get_global_rect() if panel != null else Rect2()
			var panel_fits := (panel != null and rect.position.x >= -1.0 and rect.position.y >= -1.0
				and rect.end.x <= logical_size.x + 1.0 and rect.end.y <= logical_size.y + 1.0)
			_check("%s journal stays in %dx%d window at 140%% text" % [page_id, physical_size.x, physical_size.y], panel_fits)
			all_bounds_ok = all_bounds_ok and panel_fits
			if page_id in ["inventory", "quests"]:
				var page := ui.find_child("PageContainer", true, false) as Control
				var page_rect := page.get_global_rect() if page != null else Rect2()
				var columns: Array = ["InventoryListColumn", "ItemDetailsPanel"]
				if page_id == "quests":
					columns = ["QuestListColumn", "QuestDetailsPanel"]
				for name: String in columns:
					var column := ui.find_child(name, true, false) as Control
					var column_rect := column.get_global_rect() if column != null else Rect2()
					var column_fits := (column != null and column.is_visible_in_tree()
						and column_rect.position.x >= page_rect.position.x - 1.0
						and column_rect.end.x <= page_rect.end.x + 1.0)
					if not column_fits:
						print("LR122_COLUMN_BOUNDS ", name, " page=", page_rect, " column=", column_rect)
					_check("%s stays within %s at %dx%d" % [name, page_id, physical_size.x, physical_size.y], column_fits)
					all_bounds_ok = all_bounds_ok and column_fits
		ui.call("close_page")
		await get_tree().process_frame

		var status_panel := ui.find_child("StatusPanel", true, false) as Control
		var interaction_panel := ui.find_child("InteractionPanel", true, false) as Control
		var action_bar := ui.find_child("ActionBar", true, false) as Control
		var status_rect := status_panel.get_global_rect() if status_panel != null else Rect2()
		var interaction_rect := interaction_panel.get_global_rect() if interaction_panel != null else Rect2()
		var action_rect := action_bar.get_global_rect() if action_bar != null else Rect2()
		var hud_separation_ok := (status_panel != null and interaction_panel != null and action_bar != null
			and not status_rect.intersects(interaction_rect) and not action_rect.intersects(interaction_rect))
		_check("status, action and interaction HUD zones do not overlap in %dx%d window" % [physical_size.x, physical_size.y],
			hud_separation_ok)
		all_bounds_ok = all_bounds_ok and hud_separation_ok

		var title_scene := load("res://scenes/menus/start_screen.tscn") as PackedScene
		var title := title_scene.instantiate() as Control if title_scene != null else null
		_check("title scene loads for %dx%d layout bounds" % [physical_size.x, physical_size.y], title != null)
		if title != null:
			add_child(title)
			await get_tree().process_frame
			var title_menu := title.find_child("MenuPanel", true, false) as Control
			var title_header := title.find_child("TitleHeaderPanel", true, false) as Control
			var title_heading := title.find_child("GameTitle", true, false) as Label
			var title_caption := title.find_child("VillageCaption", true, false) as Label
			var title_teaser := title.find_child("OpeningObjective", true, false) as Label
			var title_continue_status := title.find_child("ContinueStatus", true, false) as Label
			var title_new_game := title.find_child("NewGame", true, false) as Button
			var title_continue := title.find_child("Continue", true, false) as Button
			var title_style := title_menu.get_theme_stylebox("panel") as StyleBoxFlat if title_menu != null else null
			var title_header_style := title_header.get_theme_stylebox("panel") as StyleBoxFlat if title_header != null else null
			_check("fresh title consumes saved 140% and high contrast preferences",
				title.get("_ui_text_scale") == 1.4 and title.get("_high_contrast_ui")
				and title_heading != null and title_heading.get_theme_font_size("font_size") == 32
				and title_new_game != null and title_new_game.get_theme_font_size("font_size") == 24
				and title_heading.get_theme_color("font_color") == _expected_title_hc_foreground()
				and title_new_game.get_theme_color("font_color") == _expected_title_hc_foreground()
				and title_style != null and title_style.bg_color == _expected_title_hc_background()
				and title_style.border_width_left >= 3
				and title_header_style != null and title_header_style.bg_color == _expected_title_hc_background()
				and title.get("_primary_title_action") == title_new_game)
			var title_accessibility_bounds_ok := title_menu != null and title_header != null and title_heading != null \
				and title_caption != null and title_teaser != null and title_new_game != null
			if title_accessibility_bounds_ok:
				var menu_bounds := title_menu.get_global_rect()
				var header_bounds := title_header.get_global_rect()
				for control: Control in [title_heading, title_caption, title_teaser]:
					var rect := control.get_global_rect()
					if rect.position.x < header_bounds.position.x - 1.0 or rect.position.y < header_bounds.position.y - 1.0 \
						or rect.end.x > header_bounds.end.x + 1.0 or rect.end.y > header_bounds.end.y + 1.0 \
						or rect.position.x < -1.0 or rect.position.y < -1.0 \
						or rect.end.x > logical_size.x + 1.0 or rect.end.y > logical_size.y + 1.0:
						title_accessibility_bounds_ok = false
				for control: Control in [title_new_game,
					title.find_child("Settings", true, false) as Control,
					title.find_child("Quit", true, false) as Control,
					title_continue if title_continue.visible else null,
					title_continue_status if title_continue_status.visible else null]:
					if control == null:
						continue
					var rect := control.get_global_rect()
					if rect.position.x < menu_bounds.position.x - 1.0 or rect.position.y < menu_bounds.position.y - 1.0 \
						or rect.end.x > menu_bounds.end.x + 1.0 or rect.end.y > menu_bounds.end.y + 1.0 \
						or rect.position.x < -1.0 or rect.position.y < -1.0 \
						or rect.end.x > logical_size.x + 1.0 or rect.end.y > logical_size.y + 1.0:
						title_accessibility_bounds_ok = false
				if title_continue_status != null and title_continue_status.visible:
					title_accessibility_bounds_ok = title_accessibility_bounds_ok \
						and title_continue_status.get_line_count() == title_continue_status.get_visible_line_count() \
						and title_continue_status.get_global_rect().end.y <= menu_bounds.end.y + 1.0
			_check("scaled title copy stays in the upper-left header and menu actions in the lower-right panel at 140%", title_accessibility_bounds_ok)
			_check("no-save guidance remains visible inside the lower-right title panel at 140%",
				title_continue != null and not title_continue.visible and title_continue_status != null
				and title.get("_primary_title_action") == title_new_game
				and title_continue_status.visible and title_continue_status.get_line_count() == title_continue_status.get_visible_line_count()
				and title_continue_status.get_global_rect().position.y >= title_menu.get_global_rect().position.y - 1.0
				and title_continue_status.get_global_rect().end.y <= title_menu.get_global_rect().end.y + 1.0)
			var no_save_status_rect := title_continue_status.get_global_rect() if title_continue_status != null else Rect2()
			all_bounds_ok = all_bounds_ok and title_continue != null and not title_continue.visible \
				and title_continue_status != null and title_continue_status.visible \
				and title_continue_status.get_line_count() == title_continue_status.get_visible_line_count() \
				and title_continue_status.get_global_rect().end.y <= title_menu.get_global_rect().end.y + 1.0
			var title_save_fixture := SaveFileManager.new()
			title_save_fixture.game_data = DataGame.new()
			title_save_fixture.game_data.level = "res://scenes/levels/__title_missing_map_fixture__.tscn"
			var title_fixture_player := DataPlayer.new()
			title_fixture_player.hp = 8
			title_fixture_player.max_hp = 12
			title_save_fixture.player_data[1] = title_fixture_player
			var title_save_fixture_error := title_save_fixture.write_save_file()
			var title_save_fixture_written := title_save_fixture_error == OK
			if not title_save_fixture_written:
				print("TITLE_SAVED_FIXTURE_WRITE error=", title_save_fixture_error,
					" path=", SaveFileManager.get_save_file_path())
			if title_save_fixture_written:
				title.call("_check_continue")
				await get_tree().process_frame
				await get_tree().process_frame
			var saved_status_bounds_ok: bool = title_save_fixture_written and title_continue != null \
				and title_continue.visible and title_continue.disabled and title_continue_status != null \
				and title.get("_primary_title_action") == title_new_game \
				and title_continue_status.visible and title_continue_status.get_line_count() == title_continue_status.get_visible_line_count()
			if saved_status_bounds_ok:
				var saved_status_rect := title_continue_status.get_global_rect()
				var saved_menu_rect := title_menu.get_global_rect()
				saved_status_bounds_ok = saved_status_rect.position.x >= saved_menu_rect.position.x - 1.0 \
					and saved_status_rect.position.y >= saved_menu_rect.position.y - 1.0 \
					and saved_status_rect.end.x <= saved_menu_rect.end.x + 1.0 \
					and saved_status_rect.end.y <= saved_menu_rect.end.y + 1.0
			_check("saved but unavailable journey notice and Continue stay inside the title panel at 140%", saved_status_bounds_ok)
			if physical_size == Vector2i(1024, 576):
				print("TITLE_ACCESSIBILITY_PROBE locale=", TranslationServer.get_locale(),
					" selected_language=", Globals.get_selected_language(),
					" pref_scale=", Globals.user_prefs.ui_text_scale if Globals.user_prefs != null else -1.0,
					" pref_hc=", Globals.user_prefs.high_contrast_ui if Globals.user_prefs != null else false,
					" logical_viewport=", logical_size, " panel=", title_menu.get_global_rect(),
					" no_save_status=", no_save_status_rect,
					" saved_status=", title_continue_status.get_global_rect())
			if not saved_status_bounds_ok:
				print("TITLE_SAVED_STATUS_BOUNDS wrote=", title_save_fixture_written,
					" continue_visible=", title_continue.visible if title_continue != null else false,
					" continue_disabled=", title_continue.disabled if title_continue != null else false,
					" status_visible=", title_continue_status.visible if title_continue_status != null else false,
					" status_lines=", title_continue_status.get_line_count() if title_continue_status != null else -1,
					" visible_lines=", title_continue_status.get_visible_line_count() if title_continue_status != null else -1,
					" status_rect=", title_continue_status.get_global_rect() if title_continue_status != null else Rect2(),
					" panel_rect=", title_menu.get_global_rect() if title_menu != null else Rect2(),
					" copy=", title_continue_status.text if title_continue_status != null else "")
			all_bounds_ok = all_bounds_ok and saved_status_bounds_ok
			if title_save_fixture_written:
				DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveFileManager.get_save_file_path()))
				title_save_fixture.game_data.level = "res://scenes/levels/frm_han_village.tscn"
				var overwrite_fixture_error := title_save_fixture.write_save_file()
				var overwrite_fixture_written := overwrite_fixture_error == OK
				if not overwrite_fixture_written:
					print("TITLE_OVERWRITE_FIXTURE_WRITE error=", overwrite_fixture_error,
						" path=", SaveFileManager.get_save_file_path())
				if overwrite_fixture_written:
					title.call("_check_continue")
					await get_tree().process_frame
					await get_tree().process_frame
				var overwrite_dialog_ok := false
				if overwrite_fixture_written:
					overwrite_dialog_ok = await _title_overwrite_confirmation(title, logical_size)
				_check("valid saved journey allows the overwrite check without disabling Continue",
					overwrite_fixture_written and overwrite_dialog_ok)
				_check("a valid saved journey makes Continue the primary title action",
					overwrite_fixture_written and title.get("_primary_title_action") == title_continue)
				all_bounds_ok = all_bounds_ok and overwrite_fixture_written and overwrite_dialog_ok
				if overwrite_fixture_written:
					DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveFileManager.get_save_file_path()))
					title.call("_check_continue")
					await get_tree().process_frame
			for name: String in ["NewGame", "Settings", "Quit", "Continue"]:
				var button := title.find_child(name, true, false) as Control
				if button == null or not button.visible:
					continue
				var button_rect := button.get_global_rect()
				var button_fits := (button_rect.position.x >= -1.0 and button_rect.position.y >= -1.0
					and button_rect.end.x <= logical_size.x + 1.0 and button_rect.end.y <= logical_size.y + 1.0)
				_check("title %s button fits %dx%d window" % [name, physical_size.x, physical_size.y], button_fits)
				all_bounds_ok = all_bounds_ok and button_fits
			Globals.open_settings_menu()
			await get_tree().process_frame
			await get_tree().process_frame
			var menu := get_tree().root.find_child("SettingsMenu", true, false) as SettingsMenu
			var background := menu.find_child("BackgroundPanel", true, false) as Control if menu != null else null
			if menu != null:
				if _b01_title_trial_enabled():
					var original_language := Globals.get_selected_language()
					var original_language_preference := Globals.user_prefs.language
					var original_contrast := Globals.user_prefs.high_contrast_ui
					for language in ["en", "it"]:
						menu.call("_on_language_dropdown_item_selected", Const.LANGUAGES.find(language))
						await get_tree().process_frame
						var scale_label := menu.find_child("TextScaleLabel", true, false) as Label
						var contrast_label := menu.find_child("HighContrastLabel", true, false) as Label
						var hint := menu.find_child("AccessibilityHint", true, false) as Label
						var toggle := menu.find_child("HighContrastToggle", true, false) as CheckButton
						var close := menu.find_child("CloseButton", true, false) as Button
						var italian: bool = language == "it"
						var signed_copy := scale_label.text == ("Dimensione testo" if italian else "Text size") \
							and contrast_label.text == ("Alto contrasto" if italian else "High contrast") \
							and hint.text == ("Solo interfaccia; progressi invariati." if italian else "Display only; progress unchanged.") \
							and close.text == ("Torna · Esc" if italian else "Back · Esc")
						menu.call("_on_high_contrast_toggled", true)
						var on_copy := toggle.text == ("Attivo" if italian else "On")
						menu.call("_on_high_contrast_toggled", false)
						var off_copy := toggle.text == ("Disattivo" if italian else "Off")
						_check("B01 %s settings signed copy updates with language and contrast" % language, signed_copy and on_copy and off_copy)
					menu.call("_on_language_dropdown_item_selected", Const.LANGUAGES.find(original_language))
					Globals.user_prefs.language = original_language_preference
					menu.call("_on_high_contrast_toggled", original_contrast)
					await get_tree().process_frame
				menu.call("_on_text_scale_value_changed", 1.0)
				await get_tree().process_frame
				var title_default_panel := title_menu.get_theme_stylebox("panel") as StyleBoxFlat if title_menu != null else null
				var title_style_defaults: Dictionary = title.get("_title_scene_style_defaults")
				var title_panel_defaults: Dictionary = title_style_defaults.get(title_menu.get_instance_id(), {}) if title_menu != null else {}
				var authored_title_panel := title_panel_defaults.get("panel") as StyleBoxFlat
				var title_header_defaults: Dictionary = title_style_defaults.get(title_header.get_instance_id(), {}) if title_header != null else {}
				var authored_header_panel := title_header_defaults.get("panel") as StyleBoxFlat
				var title_100_layout_restored := false
				if _b01_title_trial_enabled():
					var title_scale := Vector2(logical_size.x / 640.0, logical_size.y / 360.0)
					var expected_title_header := _scale_test_rect(Rect2(21.25, 16.25, 290.625, 79.375), title_scale)
					var expected_title_menu := _scale_test_rect(Rect2(383.75, 120.625, 233.75, 213.75), title_scale)
					var expected_new_game := _scale_test_rect(Rect2(396.875, 202.5, 207.5, 35.625), title_scale)
					title_100_layout_restored = (_rect_matches(title_header.get_global_rect(), expected_title_header)
						and _rect_matches(title_menu.get_global_rect(), expected_title_menu)
						and _rect_matches(title_new_game.get_global_rect(), expected_new_game)
						and is_equal_approx(title_new_game.custom_minimum_size.x, expected_new_game.size.x))
				else:
					title_100_layout_restored = (title_new_game.custom_minimum_size.x == 226.0
						and title_menu.offset_left == 371.0 and title_menu.offset_right == 621.0
						and title_header.offset_left == 24.0 and title_header.offset_right == 318.0)
				var default_size_restored: bool = (title_heading != null and title_heading.get_theme_font_size("font_size") == 23
					and title_heading.has_theme_font_size_override("font_size")
					and title_new_game != null and title_new_game.get_theme_font_size("font_size") == 17
					and title_new_game.has_theme_font_size_override("font_size")
					and (title.find_child("GridContainer", true, false) as GridContainer).columns == 1
					and title_menu != null and title_header != null and title_100_layout_restored
					and title_default_panel != null and title_default_panel.bg_color == _expected_title_hc_background()
					and title_default_panel.border_width_left >= 3
					and authored_header_panel != null
					and title.get("_title_accessibility_style_mode") == "high_contrast")
				var title_100_controls_inside := title_menu != null and title_continue_status != null
				if title_100_controls_inside:
					var title_100_panel_bounds := title_menu.get_global_rect()
					for control: Control in [title_new_game, title.find_child("Settings", true, false) as Control,
						title.find_child("Quit", true, false) as Control,
						title_continue if title_continue.visible else null,
						title_continue_status if title_continue_status.visible else null]:
						if control == null:
							continue
						var rect := control.get_global_rect()
						if rect.position.x < title_100_panel_bounds.position.x - 1.0 \
							or rect.end.x > title_100_panel_bounds.end.x + 1.0 \
							or rect.position.y < title_100_panel_bounds.position.y - 1.0 \
							or rect.end.y > title_100_panel_bounds.end.y + 1.0:
							title_100_controls_inside = false
				_check("100% title actions and visible save guidance stay inside the lower-right panel", title_100_controls_inside)
				default_size_restored = default_size_restored and title_100_controls_inside
				var title_confirmation := title.get("new_game_confirmation") as ConfirmationDialog
				var confirmation_label := title_confirmation.get_label() if title_confirmation != null else null
				var confirmation_ok := title_confirmation.get_ok_button() if title_confirmation != null else null
				var confirmation_cancel := title_confirmation.get_cancel_button() if title_confirmation != null else null
				var confirmation_base_size := int(confirmation_label.get_meta("start_screen_base_font_size", 0)) if confirmation_label != null else 0
				var confirmation_theme: Theme = title_confirmation.theme if title_confirmation != null else null
				var confirmation_panel_style := confirmation_theme.get_stylebox("panel", "AcceptDialog") if confirmation_theme != null else null
				var confirmation_hc_panel := (confirmation_panel_style is StyleBoxFlat
					and (confirmation_panel_style as StyleBoxFlat).bg_color == _expected_title_hc_background()
					and (confirmation_panel_style as StyleBoxFlat).border_color == Color("fff0a8")
					and (confirmation_panel_style as StyleBoxFlat).get_border_width(SIDE_LEFT) >= 3)
				var confirmation_100_restored: bool = (title_confirmation != null and confirmation_label != null
					and confirmation_ok != null and confirmation_cancel != null
					and confirmation_label.get_theme_font_size("font_size") == confirmation_base_size
					and confirmation_ok.get_theme_font_size("font_size") == int(confirmation_ok.get_meta("start_screen_base_font_size", 0))
					and confirmation_cancel.get_theme_font_size("font_size") == int(confirmation_cancel.get_meta("start_screen_base_font_size", 0))
					and confirmation_hc_panel)
				if not confirmation_100_restored:
					print("TITLE_OVERWRITE_100 theme_panel=", confirmation_panel_style,
						" label_font=", confirmation_label.get_theme_font_size("font_size") if confirmation_label != null else -1,
						" label_base=", confirmation_base_size,
						" ok_font=", confirmation_ok.get_theme_font_size("font_size") if confirmation_ok != null else -1,
						" ok_base=", confirmation_ok.get_meta("start_screen_base_font_size", -1) if confirmation_ok != null else -1)
				_check("live title setting restores overwrite dialog to authored 100% text while its native HC panel remains", confirmation_100_restored)
				default_size_restored = default_size_restored and confirmation_100_restored
				_check("live title setting restores authored 100% font sizes and split-panel geometry while HC remains active", default_size_restored)
				if not default_size_restored:
					print("TITLE_100_RESTORE title_size=", title_heading.get_theme_font_size("font_size") if title_heading != null else -1,
						" title_override=", title_heading.has_theme_font_size_override("font_size") if title_heading != null else false,
						" button_size=", title_new_game.get_theme_font_size("font_size") if title_new_game != null else -1,
						" button_override=", title_new_game.has_theme_font_size_override("font_size") if title_new_game != null else false,
						" panel_offsets=", title_menu.offset_left if title_menu != null else -1.0, ",", title_menu.offset_right if title_menu != null else -1.0,
						" header_offsets=", title_header.offset_left if title_header != null else -1.0, ",", title_header.offset_right if title_header != null else -1.0,
						" actual_panel=", title_default_panel.bg_color if title_default_panel != null else Color.TRANSPARENT,
						" saved_panel=", authored_title_panel.bg_color if authored_title_panel != null else Color.TRANSPARENT,
						" mode=", title.get("_title_accessibility_style_mode"))
				menu.call("_on_high_contrast_toggled", false)
				await get_tree().process_frame
				confirmation_panel_style = confirmation_theme.get_stylebox("panel", "AcceptDialog") if confirmation_theme != null else null
				var title_color_defaults: Dictionary = title.get("_title_scene_color_defaults")
				var version_defaults: Dictionary = title_color_defaults.get(title.find_child("VersionNum", true, false).get_instance_id(), {})
				var title_scene_color_restored: bool = (title.get("_title_accessibility_style_mode") != "high_contrast"
					and title.find_child("VersionNum", true, false).get_theme_color("font_color") == version_defaults.get("font_color")
					and title_heading.get_theme_color("font_color") != Color("fffdf3"))
				var confirmation_color_defaults: Dictionary = title.get("_title_scene_color_defaults")
				var confirmation_label_defaults: Dictionary = confirmation_color_defaults.get(confirmation_label.get_instance_id(), {}) if confirmation_label != null else {}
				var confirmation_paper_restored: bool = (confirmation_label != null and confirmation_label.get_theme_color("font_color") == confirmation_label_defaults.get("font_color")
					and confirmation_ok != null and confirmation_ok.get_theme_color("font_color") == confirmation_color_defaults.get(confirmation_ok.get_instance_id(), {}).get("font_color")
					and _native_confirmation_panel_matches_title_mode(title, confirmation_theme))
				title_scene_color_restored = title_scene_color_restored and confirmation_paper_restored
				_check("high contrast can be disabled on the title and restores its scene/paper colors", title_scene_color_restored)
				menu.call("_on_high_contrast_toggled", true)
				await get_tree().process_frame
				confirmation_panel_style = confirmation_theme.get_stylebox("panel", "AcceptDialog") if confirmation_theme != null else null
				var confirmation_high_contrast: bool = (confirmation_label != null and confirmation_label.get_theme_color("font_color") == _expected_title_hc_foreground()
					and confirmation_ok != null and confirmation_ok.get_theme_color("font_color") == _expected_title_hc_foreground()
					and confirmation_panel_style is StyleBoxFlat
					and (confirmation_panel_style as StyleBoxFlat).bg_color == _expected_title_hc_background())
				_check("overwrite dialog restores high contrast without changing authored 100% text size",
					confirmation_high_contrast and confirmation_label.get_theme_font_size("font_size") == confirmation_base_size)
				_check("title restores high contrast without changing authored 100% text size",
					bool(title.get("_high_contrast_ui")) and title_heading.get_theme_font_size("font_size") == 23
					and title_heading.get_theme_color("font_color") == _expected_title_hc_foreground())
				menu.call("_on_text_scale_value_changed", 1.4)
				await get_tree().process_frame
				_check("live title setting restores the persisted 140% value",
					title_heading != null and title_heading.get_theme_font_size("font_size") == 32)
			var background_rect := background.get_global_rect() if background != null else Rect2()
			var background_fits := (background != null and background_rect.position.x >= -1.0
				and background_rect.position.y >= -1.0 and background_rect.end.x <= logical_size.x + 1.0
				and background_rect.end.y <= logical_size.y + 1.0)
			_check("settings background fits %dx%d window" % [physical_size.x, physical_size.y], background_fits)
			all_bounds_ok = all_bounds_ok and background_fits
			var settings_heading := menu.find_child("Heading", true, false) as Control if menu != null else null
			var settings_close := menu.find_child("CloseButton", true, false) as Control if menu != null else null
			var heading_rect := settings_heading.get_global_rect() if settings_heading != null else Rect2()
			var close_rect := settings_close.get_global_rect() if settings_close != null else Rect2()
			var safe_inset := 8.0
			var settings_vertical_margins_fit := (settings_heading != null and settings_close != null
				and heading_rect.position.y >= safe_inset
				and close_rect.end.y <= logical_size.y - safe_inset)
			if not settings_vertical_margins_fit:
				print("UI_SETTINGS_VERTICAL_BOUNDS size=", physical_size, " logical=", logical_size,
					" heading=", heading_rect, " close=", close_rect)
			_check("settings title and Close keep safe vertical margins at 140%% in %dx%d" % [physical_size.x, physical_size.y],
				settings_vertical_margins_fit)
			all_bounds_ok = all_bounds_ok and settings_vertical_margins_fit
			var music_label := menu.find_child("MusicVol", true, false) as Label if menu != null else null
			var heading_base_size := int(settings_heading.get_meta("settings_base_font_size", 32)) if settings_heading != null else 0
			var music_base_size := int(music_label.get_meta("settings_base_font_size", 0)) if music_label != null else 0
			_check("compact settings title fits while control labels retain the selected 140% scale",
				settings_heading != null and music_label != null
					and settings_heading.get_theme_font_size("font_size") == heading_base_size
					and music_label.get_theme_font_size("font_size") == roundi(float(music_base_size) * 1.4))
			var interactive: Array[Control] = []
			if menu != null:
				for name: String in ["MusicSlider", "SFXSlider", "LanguageDropdown", "TextScaleSlider", "HighContrastToggle", "CloseButton"]:
					var control := menu.find_child(name, true, false) as Control
					if control == null:
						all_bounds_ok = false
						continue
					var control_rect := control.get_global_rect()
					var control_fits := (background_fits and control_rect.position.x >= background_rect.position.x - 1.0
						and control_rect.position.y >= background_rect.position.y - 1.0
						and control_rect.end.x <= background_rect.end.x + 1.0
						and control_rect.end.y <= background_rect.end.y + 1.0)
					if not control_fits:
						print("LR122_CONTROL_BOUNDS ", name, " background=", background_rect, " control=", control_rect)
					_check("settings %s fits its panel at %dx%d" % [name, physical_size.x, physical_size.y], control_fits)
					all_bounds_ok = all_bounds_ok and control_fits
					interactive.append(control)
			for i: int in range(interactive.size()):
				for j: int in range(i + 1, interactive.size()):
					var no_overlap := not interactive[i].get_global_rect().intersects(interactive[j].get_global_rect())
					_check("settings controls %s and %s do not overlap at %dx%d" % [
						interactive[i].name, interactive[j].name, physical_size.x, physical_size.y], no_overlap)
					all_bounds_ok = all_bounds_ok and no_overlap
			if menu != null:
				var layout_before_resize := _settings_layout_snapshot(menu)
				window.size = Vector2i(1280, 400)
				await get_tree().process_frame
				await get_tree().process_frame
				var compact_layout := _settings_layout_snapshot(menu)
				var compact_applied := (int(compact_layout.get("vbox_separation", -1)) == 0
					and int(compact_layout.get("grid_v_separation", -1)) == 0
					and int(compact_layout.get("outer_top", -1)) == 9
					and int(compact_layout.get("outer_bottom", -1)) == 9
					and int(compact_layout.get("grid_top", -1)) == 0
					and int(compact_layout.get("grid_bottom", -1)) == 0
					and Vector2(compact_layout.get("separator_size", Vector2.INF)).y == 0.0)
				_check("settings layout compacts when viewport height shrinks", compact_applied)
				all_bounds_ok = all_bounds_ok and compact_applied
				window.size = physical_size
				await get_tree().process_frame
				await get_tree().process_frame
				var restored_layout: Dictionary = _settings_layout_snapshot(menu)
				var layout_restored: bool = restored_layout == layout_before_resize
				_check("settings layout restores desktop spacing when viewport grows", layout_restored)
				all_bounds_ok = all_bounds_ok and layout_restored
			if menu != null:
				menu.close_settings()
				await get_tree().process_frame
			title.queue_free()
			await get_tree().process_frame

	ui.call("apply_accessibility_preferences", old_scale, old_contrast)
	if previous_prefs != null:
		Globals.user_prefs = previous_prefs
		previous_prefs.save()
	# SettingsMenu applies the saved language when each instance opens. Restore
	# the source-copy locale used by this runner before later Chinese assertions.
	TranslationServer.set_locale("zh_CN")
	window.size = original_window_size
	return all_bounds_ok


func _b01_title_trial_enabled() -> bool:
	return OS.get_environment("FRM_B01_TITLE_V03R2_TRIAL") == "1"


func _expected_title_hc_background() -> Color:
	return Color("182724") if _b01_title_trial_enabled() else Color("202a29")


func _expected_title_hc_foreground() -> Color:
	return Color("fff9ec") if _b01_title_trial_enabled() else Color("fffdf3")


func _scale_test_rect(rect: Rect2, scale: Vector2) -> Rect2:
	return Rect2(rect.position * scale, rect.size * scale)


func _rect_matches(actual: Rect2, expected: Rect2) -> bool:
	return (actual.position.distance_to(expected.position) <= 1.0
		and actual.size.distance_to(expected.size) <= 1.0)


func _settings_layout_snapshot(menu: SettingsMenu) -> Dictionary:
	var root_layout := menu.find_child("VBoxContainer", true, false) as VBoxContainer
	var grid := menu.find_child("GridContainer", true, false) as GridContainer
	var outer_margin := menu.get_node_or_null("Panel/BackgroundPanel/MarginContainer") as MarginContainer
	var grid_margin := menu.get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/MarginContainer") as MarginContainer
	var separator := menu.get_node_or_null("Panel/BackgroundPanel/MarginContainer/VBoxContainer/Panel") as Control
	return {
		"vbox_separation": root_layout.get_theme_constant("separation") if root_layout != null else -1,
		"vbox_has_override": root_layout.has_theme_constant_override("separation") if root_layout != null else false,
		"grid_v_separation": grid.get_theme_constant("v_separation") if grid != null else -1,
		"grid_has_override": grid.has_theme_constant_override("v_separation") if grid != null else false,
		"outer_top": outer_margin.get_theme_constant("margin_top") if outer_margin != null else -1,
		"outer_bottom": outer_margin.get_theme_constant("margin_bottom") if outer_margin != null else -1,
		"grid_top": grid_margin.get_theme_constant("margin_top") if grid_margin != null else -1,
		"grid_bottom": grid_margin.get_theme_constant("margin_bottom") if grid_margin != null else -1,
		"separator_size": separator.custom_minimum_size if separator != null else Vector2.INF,
	}


func _title_overwrite_confirmation(title: Control, logical_size: Vector2) -> bool:
	var dialog := title.get("new_game_confirmation") as ConfirmationDialog
	var body_label := dialog.get_label() if dialog != null else null
	var ok_button := dialog.get_ok_button() if dialog != null else null
	var cancel_button := dialog.get_cancel_button() if dialog != null else null
	var continue_button := title.find_child("Continue", true, false) as Button
	if dialog == null or body_label == null or ok_button == null or cancel_button == null or continue_button == null:
		_check("native overwrite dialog exposes its body, OK, Cancel and Continue controls", false)
		return false
	var body_base := int(body_label.get_meta("start_screen_base_font_size", 0))
	var ok_base := int(ok_button.get_meta("start_screen_base_font_size", 0))
	var cancel_base := int(cancel_button.get_meta("start_screen_base_font_size", 0))
	var dialog_theme: Theme = dialog.theme
	var panel_style := dialog_theme.get_stylebox("panel", "AcceptDialog") as StyleBoxFlat if dialog_theme != null else null
	var high_contrast_applied := (body_base > 0 and ok_base > 0 and cancel_base > 0
		and body_label.get_theme_font_size("font_size") == roundi(float(body_base) * 1.4)
		and ok_button.get_theme_font_size("font_size") == roundi(float(ok_base) * 1.4)
		and cancel_button.get_theme_font_size("font_size") == roundi(float(cancel_base) * 1.4)
		and body_label.get_theme_color("font_color") == _expected_title_hc_foreground()
		and ok_button.get_theme_color("font_color") == _expected_title_hc_foreground()
		and cancel_button.get_theme_color("font_color") == _expected_title_hc_foreground()
		and panel_style != null and panel_style.bg_color == _expected_title_hc_background() and panel_style.border_width_left >= 3
		and dialog.dialog_autowrap and dialog.wrap_controls
		and dialog.find_child("AccessibilityBackdrop", true, false) == null)
	if not high_contrast_applied:
		var parent_chain: Array[String] = []
		var cursor: Node = body_label
		while cursor != null and cursor != dialog:
			parent_chain.append("%s:%s" % [cursor.name, cursor.get_class()])
			cursor = cursor.get_parent()
		print("TITLE_OVERWRITE_STYLE body=", body_base, "/", body_label.get_theme_font_size("font_size"), "/", body_label.get_theme_color("font_color"),
			" ok=", ok_base, "/", ok_button.get_theme_font_size("font_size"), "/", ok_button.get_theme_color("font_color"),
			" cancel=", cancel_base, "/", cancel_button.get_theme_font_size("font_size"), "/", cancel_button.get_theme_color("font_color"),
			" dialog_theme=", dialog_theme, " native_panel_style=", panel_style, " chain=", parent_chain)
	_check("overwrite body and native actions consume 140% high-contrast styles through the dialog Theme", high_contrast_applied)
	var confirmation_connection := dialog.confirmed.is_connected(Callable(title, "_start_new_game"))
	var before_hash := FileAccess.get_sha256(SaveFileManager.get_save_file_path())
	title.call("_on_new_game_button_up")
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var dialog_size := Vector2(dialog.size)
	var body_rect := body_label.get_global_rect()
	var ok_rect := ok_button.get_global_rect()
	var cancel_rect := cancel_button.get_global_rect()
	var dialog_bounds := Rect2(Vector2.ZERO, dialog_size)
	var dialog_rect := Rect2(Vector2(dialog.position), dialog_size)
	var signed_b01_dialog_size := _scale_test_rect(Rect2(0.0, 0.0, 367.5, 193.75),
		Vector2(logical_size.x / 640.0, logical_size.y / 360.0)).size
	var signed_b01_dialog_geometry := (not _b01_title_trial_enabled()
		or dialog_size.distance_to(signed_b01_dialog_size) <= 1.0)
	var dialog_in_viewport := (dialog_rect.position.x >= 8.0 and dialog_rect.position.y >= 8.0
		and dialog_rect.end.x <= logical_size.x - 8.0 and dialog_rect.end.y <= logical_size.y - 8.0)
	var controls_fit: bool = (dialog.visible and dialog.is_inside_tree()
		and dialog_size.x > 0.0 and dialog_size.y > 0.0
		and signed_b01_dialog_geometry
		and dialog_in_viewport
		and body_rect.position.x >= dialog_bounds.position.x - 1.0 and body_rect.position.y >= dialog_bounds.position.y - 1.0
		and body_rect.end.x <= dialog_bounds.end.x + 1.0 and body_rect.end.y <= dialog_bounds.end.y + 1.0
		and ok_rect.position.x >= dialog_bounds.position.x - 1.0 and ok_rect.position.y >= dialog_bounds.position.y - 1.0
		and ok_rect.end.x <= dialog_bounds.end.x + 1.0 and ok_rect.end.y <= dialog_bounds.end.y + 1.0
		and cancel_rect.position.x >= dialog_bounds.position.x - 1.0 and cancel_rect.position.y >= dialog_bounds.position.y - 1.0
		and cancel_rect.end.x <= dialog_bounds.end.x + 1.0 and cancel_rect.end.y <= dialog_bounds.end.y + 1.0
		and body_label.is_visible_in_tree() and ok_button.is_visible_in_tree() and cancel_button.is_visible_in_tree()
		and not body_rect.intersects(ok_rect) and not body_rect.intersects(cancel_rect))
	var native_word_wrap: bool = (body_label.autowrap_mode == TextServer.AUTOWRAP_WORD
		or body_label.autowrap_mode == TextServer.AUTOWRAP_WORD_SMART)
	var expected_body_copy := tr("NEW_GAME_OVERWRITE_BODY")
	if _b01_title_trial_enabled() and TranslationServer.get_locale().to_lower() == "zh_cn":
		expected_body_copy = "新旅程从开篇开始。\n首次保存将替换当前存档。\n取消将保留已有存档。"
	var copy_fits: bool = (native_word_wrap
		and body_label.text == expected_body_copy
		and body_label.get_line_count() > 0 and body_label.get_line_count() == body_label.get_visible_line_count())
	var after_open_hash := FileAccess.get_sha256(SaveFileManager.get_save_file_path())
	var no_write_before_confirm := SaveFileManager.save_file_exists() and before_hash == after_open_hash
	_check("scaled overwrite explanation and both native actions fit inside the viewport-sized dialog", controls_fit and copy_fits)
	_check("opening overwrite confirmation does not write to the existing save", no_write_before_confirm)
	_check("overwrite confirmation preserves its existing confirmed-to-new-game connection", confirmation_connection)
	if logical_size.x <= 640.0:
		var body_line_height: Variant = body_label.call("get_line_height") if body_label.has_method("get_line_height") else null
		var dialog_contents_minimum: Variant = dialog.call("get_contents_minimum_size") if dialog.has_method("get_contents_minimum_size") else null
		print("TITLE_OVERWRITE_PROBE viewport=", logical_size, " dialog_rect=", dialog_rect,
			" dialog_size=", dialog.size,
			" body=", body_rect, " body_lines=", body_label.get_line_count(), "/", body_label.get_visible_line_count(),
			" ok=", ok_rect, " cancel=", cancel_rect,
			" dialog_min=", dialog.min_size, " dialog_wrap=", dialog.wrap_controls,
			" body_min=", body_label.get_minimum_size(), " body_combined_min=", body_label.get_combined_minimum_size(),
			" body_custom_min=", body_label.custom_minimum_size, " body_line_height=", body_line_height,
			" dialog_has_content_min=", dialog.has_method("get_contents_minimum_size"), " dialog_content_min=", dialog_contents_minimum,
			" panel_min=", panel_style.get_minimum_size() if panel_style != null else Vector2.INF,
			" panel_margins=", panel_style.get_margin(SIDE_LEFT) if panel_style != null else -1.0, ",",
			panel_style.get_margin(SIDE_TOP) if panel_style != null else -1.0, ",",
			panel_style.get_margin(SIDE_RIGHT) if panel_style != null else -1.0, ",",
			panel_style.get_margin(SIDE_BOTTOM) if panel_style != null else -1.0,
			" cancel_focus=", cancel_button.has_focus())
	if not (controls_fit and copy_fits):
		print("TITLE_OVERWRITE_BOUNDS viewport=", logical_size, " dialog_rect=", dialog_rect,
			" dialog_size=", dialog.size,
			" body=", body_rect, " body_lines=", body_label.get_line_count(), "/", body_label.get_visible_line_count(),
			" ok=", ok_rect, " cancel=", cancel_rect,
			" dialog_position=", dialog.position, " parent_window=", get_tree().root.size,
			" visible=", dialog.visible, "/", dialog.is_inside_tree(), " dialog_in_viewport=", dialog_in_viewport,
			" body_visible=", body_label.is_visible_in_tree(), " button_visible=", ok_button.is_visible_in_tree(), "/", cancel_button.is_visible_in_tree(),
			" body_intersects_buttons=", body_rect.intersects(ok_rect), "/", body_rect.intersects(cancel_rect),
			" copy_fit=", copy_fits, " autowrap=", body_label.autowrap_mode,
			" text_matches_expected=", body_label.text == expected_body_copy,
			" body_text=", body_label.text)
	var cancel_focus := cancel_button.has_focus()
	cancel_button.pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var after_cancel_hash := FileAccess.get_sha256(SaveFileManager.get_save_file_path())
	var cancel_preserves_continue := (not dialog.visible and continue_button.visible and not continue_button.disabled
		and SaveFileManager.save_file_exists() and after_open_hash == after_cancel_hash and cancel_focus)
	_check("Cancel closes overwrite confirmation and leaves the existing journey available to Continue", cancel_preserves_continue)
	var chinese_copy := dialog.dialog_text
	var source_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	await get_tree().process_frame
	var english_copy: String = tr("NEW_GAME_OVERWRITE_BODY")
	var b01_english_copy_matches := true
	if _b01_title_trial_enabled():
		english_copy = "Start from the beginning.\nFirst save replaces this file.\nCancel keeps the old save."
		b01_english_copy_matches = (dialog.title == "Replace existing save?" and dialog.dialog_text == english_copy)
	TranslationServer.set_locale(source_locale)
	await get_tree().process_frame
	dialog.dialog_text = english_copy
	title.call("_on_new_game_button_up")
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var english_dialog_rect := Rect2(Vector2(dialog.position), Vector2(dialog.size))
	var english_dialog_bounds := Rect2(Vector2.ZERO, Vector2(dialog.size))
	var english_body_rect := body_label.get_global_rect()
	var english_ok_rect := ok_button.get_global_rect()
	var english_cancel_rect := cancel_button.get_global_rect()
	var english_controls_fit: bool = (dialog.visible and english_dialog_rect.position.x >= 8.0
		and english_dialog_rect.position.y >= 8.0 and english_dialog_rect.end.x <= logical_size.x - 8.0
		and english_dialog_rect.end.y <= logical_size.y - 8.0
		and english_body_rect.position.x >= english_dialog_bounds.position.x - 1.0
		and english_body_rect.position.y >= english_dialog_bounds.position.y - 1.0
		and english_body_rect.end.x <= english_dialog_bounds.end.x + 1.0
		and english_body_rect.end.y <= english_dialog_bounds.end.y + 1.0
		and english_ok_rect.position.x >= english_dialog_bounds.position.x - 1.0
		and english_ok_rect.position.y >= english_dialog_bounds.position.y - 1.0
		and english_ok_rect.end.x <= english_dialog_bounds.end.x + 1.0
		and english_ok_rect.end.y <= english_dialog_bounds.end.y + 1.0
		and english_cancel_rect.position.x >= english_dialog_bounds.position.x - 1.0
		and english_cancel_rect.position.y >= english_dialog_bounds.position.y - 1.0
		and english_cancel_rect.end.x <= english_dialog_bounds.end.x + 1.0
		and english_cancel_rect.end.y <= english_dialog_bounds.end.y + 1.0
		and not english_body_rect.intersects(english_ok_rect)
		and not english_body_rect.intersects(english_cancel_rect))
	var english_copy_fits: bool = (b01_english_copy_matches
		and (_b01_title_trial_enabled() or english_copy.length() > chinese_copy.length())
		and body_label.text == english_copy and native_word_wrap
		and body_label.get_line_count() > 0
		and body_label.get_line_count() == body_label.get_visible_line_count()
		and english_controls_fit)
	var english_copy_label := "B01 signed English overwrite copy stays fully visible above both native actions at 140%" if _b01_title_trial_enabled() else "long English overwrite copy wraps fully above both native actions at 140%"
	_check(english_copy_label, english_copy_fits)
	var english_before_cancel_hash := FileAccess.get_sha256(SaveFileManager.get_save_file_path())
	cancel_button.pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var english_cancel_preserves_continue := (not dialog.visible and continue_button.visible
		and not continue_button.disabled and SaveFileManager.save_file_exists()
		and after_open_hash == english_before_cancel_hash
		and english_before_cancel_hash == FileAccess.get_sha256(SaveFileManager.get_save_file_path()))
	_check("closing the English overwrite confirmation leaves the existing journey unchanged", english_cancel_preserves_continue)
	dialog.dialog_text = chinese_copy
	return (high_contrast_applied and controls_fit and copy_fits and no_write_before_confirm
		and confirmation_connection and cancel_preserves_continue and english_copy_fits
		and english_cancel_preserves_continue)


func _native_confirmation_panel_matches_title_mode(title: Control, dialog_theme: Theme) -> bool:
	if dialog_theme == null:
		return false
	var style := dialog_theme.get_stylebox("panel", "AcceptDialog")
	match str(title.get("_title_accessibility_style_mode")):
		"high_contrast":
			return style is StyleBoxFlat and (style as StyleBoxFlat).bg_color == _expected_title_hc_background()
		"paper":
			return style is StyleBoxTexture and (style as StyleBoxTexture).texture != null
		_:
			var original := title.get("_new_game_confirmation_default_panel_style") as StyleBox
			if style == null or original == null or style.get_class() != original.get_class():
				return false
			if style is StyleBoxFlat and original is StyleBoxFlat:
				return ((style as StyleBoxFlat).bg_color == (original as StyleBoxFlat).bg_color
					and (style as StyleBoxFlat).border_color == (original as StyleBoxFlat).border_color)
			return true


func _nps_pause_guard(ui: CanvasLayer) -> bool:
	ui.call("close_page")
	await get_tree().process_frame
	var busy := FakeConductor.new()
	busy.name = "NPSConductor"
	add_child(busy)
	var blocked: bool = not ui.call("open_page", "pause") and not get_tree().paused
	busy.queue_free()
	await get_tree().process_frame
	return blocked


func _save_failure_keeps_pause(ui: CanvasLayer) -> bool:
	var original_path := SaveFileManager.test_save_file_path
	SaveFileManager.test_save_file_path = "user://u3-missing-save-directory/fail.tres"
	var button := ui.find_child("SaveButton", true, false) as Button
	button.pressed.emit()
	var result: bool = (get_tree().paused and ui.find_child("ModalOverlay", true, false).visible
		and str(ui.find_child("StatusMessage", true, false).text).begins_with("保存失败")
		and str(ui.find_child("SaveSlotStatus", true, false).text) == SaveFileManager.get_save_slot_status_copy())
	SaveFileManager.test_save_file_path = original_path
	return result


func _save_and_verify(ui: CanvasLayer, owner: SaveFileManager, original: DataPlayer) -> bool:
	var button := ui.find_child("SaveButton", true, false) as Button
	if button == null:
		return false
	button.pressed.emit()
	if not FileAccess.file_exists(SaveFileManager.get_save_file_path()):
		return false
	var loaded := SaveFileManager.load_save_file() as SaveFileManager
	return (loaded != null and loaded.game_data.quest_state.get("quest-done", {}).get("status") == "completed"
		and loaded.player_data.get(1).experience == original.experience
		and loaded.player_data.get(1).inventory.size() == original.inventory.size()
		and ui.find_child("StatusMessage", true, false).text == "进度已保存。"
		and str(ui.find_child("SaveSlotStatus", true, false).text) == SaveFileManager.get_save_slot_status_copy())


func _open_and_close_settings(ui: CanvasLayer, button: Button) -> bool:
	button.grab_focus()
	_check("pause settings starts from its focused visible invoking button",
		get_viewport().gui_get_focus_owner() == button and button.is_visible_in_tree())
	button.pressed.emit()
	var menu := get_tree().root.find_child("SettingsMenu", true, false)
	if menu == null or not get_tree().paused or ui.find_child("ModalOverlay", true, false).visible:
		return false
	_check("settings captures the invoking pause button before it hides",
		menu.get("_previous_focus") == button)
	_check("pause settings invoking button is hidden while settings is open",
		not button.is_visible_in_tree())
	var scale_slider := menu.find_child("TextScaleSlider", true, false) as HSlider
	var scale_copy := menu.find_child("TextScaleValue", true, false) as Label
	var contrast_toggle := menu.find_child("HighContrastToggle", true, false) as CheckButton
	var prefs: UserPrefs = Globals.user_prefs if is_instance_valid(Globals) else null
	if scale_slider == null or scale_copy == null or contrast_toggle == null or prefs == null:
		menu.free()
		return false
	var original_scale := prefs.ui_text_scale
	var original_contrast := prefs.high_contrast_ui
	var test_scale := 1.2 if not is_equal_approx(original_scale, 1.2) else 1.3
	scale_slider.set_value_no_signal(test_scale)
	scale_slider.value_changed.emit(test_scale)
	var text_scale_applied := is_equal_approx(float(ui.get("_ui_text_scale")), test_scale)
	var page_title := ui.find_child("PageTitle", true, false) as Label
	var expected_title_size := roundi(float(page_title.get_meta("accessibility_base_font_size")) * test_scale) if page_title != null else 0
	var rendered_text_scale := page_title != null and page_title.get_theme_font_size("font_size") == expected_title_size
	contrast_toggle.set_pressed_no_signal(true)
	contrast_toggle.toggled.emit(true)
	var focus_button := ui.find_child("CloseButton", true, false) as Button
	var focus_style := focus_button.get_theme_stylebox("focus") as StyleBoxFlat if focus_button != null else null
	var contrast_applied := bool(ui.get("_high_contrast_ui")) and focus_style != null and focus_style.border_width_left >= 3
	contrast_toggle.set_pressed_no_signal(false)
	contrast_toggle.toggled.emit(false)
	var contrast_can_be_disabled := not bool(ui.get("_high_contrast_ui"))
	var scale_copy_ok := scale_copy.text == "%d%%" % roundi(test_scale * 100.0)
	menu.close_settings()
	await get_tree().process_frame
	_check("closing gameplay settings releases focus from hidden controls",
		get_viewport().gui_get_focus_owner() == null)
	prefs.ui_text_scale = original_scale
	prefs.high_contrast_ui = original_contrast
	prefs.save()
	Globals.user_prefs = prefs
	ui.call("apply_accessibility_preferences", original_scale, original_contrast)
	return (text_scale_applied and rendered_text_scale and scale_copy_ok
		and contrast_applied and contrast_can_be_disabled)


func _title_settings_focus() -> bool:
	var packed := load("res://scenes/menus/start_screen.tscn") as PackedScene
	var title := packed.instantiate() as Control if packed != null else null
	if title == null:
		return false
	get_tree().root.add_child(title)
	await get_tree().process_frame
	var settings_button := title.find_child("Settings", true, false) as Button
	if settings_button == null:
		title.queue_free()
		return false
	settings_button.grab_focus()
	title.call("_on_settings_button_up")
	await get_tree().process_frame
	var first_menu := get_tree().root.find_child("SettingsMenu", true, false) as SettingsMenu
	var slider := first_menu.find_child("MusicSlider", true, false) as HSlider if first_menu != null else null
	var opened_with_focus := first_menu != null and get_tree().paused and slider != null \
		and get_viewport().gui_get_focus_owner() == slider
	if first_menu != null:
		first_menu.close_settings()
	await get_tree().process_frame
	var restored_focus := not get_tree().paused and get_viewport().gui_get_focus_owner() == settings_button
	title.call("_on_settings_button_up")
	await get_tree().process_frame
	var reopened_menu := get_tree().root.find_child("SettingsMenu", true, false) as SettingsMenu
	var reopened := reopened_menu != null and get_tree().paused
	if reopened_menu != null:
		reopened_menu.close_settings()
	await get_tree().process_frame
	title.queue_free()
	await get_tree().process_frame
	return opened_with_focus and restored_focus and reopened and not get_tree().paused


func _resume(ui: CanvasLayer) -> bool:
	if not get_tree().paused:
		return false
	var button := ui.find_child("ResumeButton", true, false) as Button
	if button == null:
		return false
	button.pressed.emit()
	return not get_tree().paused and not ui.find_child("ModalOverlay", true, false).visible


func _finish(save_path: String) -> void:
	print("UI_QA_RESULT passed=", passed, " failed=", failures.size())
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	SaveFileManager.test_save_file_path = ""
	get_tree().quit(0 if failures.is_empty() else 2)
