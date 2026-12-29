extends Node

class TestPlayer extends Node:
	var inventory: Inventory

var passed := 0
var failures: Array[String] = []
var _test_player: TestPlayer
var _test_inventory: Inventory


func _ready() -> void:
	call_deferred("_run")


func _check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("CHECK_ITEMS_PASS ", label)
	else:
		failures.append(label)
		push_error("CHECK_ITEMS_FAIL " + label)


func _content(item: DataItem, quantity: int) -> ContentItem:
	var content := ContentItem.new()
	content.item = item
	content.quantity = quantity
	return content


func _quantity(inventory: Inventory, item: DataItem) -> int:
	var total := 0
	for content: ContentItem in inventory.items:
		if content != null and content.item == item:
			total += content.quantity
	return total


func _run() -> void:
	var inventory_scene := load("res://components/inventory.tscn") as PackedScene
	if inventory_scene == null:
		_check("real inventory scene loads", false)
		_finish()
		return
	_test_player = TestPlayer.new()
	_test_inventory = inventory_scene.instantiate() as Inventory
	var player := _test_player
	var inventory := _test_inventory
	player.inventory = inventory
	add_child(player)
	player.add_child(inventory)
	await get_tree().process_frame
	_check("real inventory scene loads", inventory != null)
	if inventory == null:
		_finish()
		return

	var item_a := DataItem.new()
	item_a.resource_name = "Required A"
	var item_b := DataItem.new()
	item_b.resource_name = "Required B"
	inventory.add_item(item_a, 2)

	var multi_item_check := CheckItems.new()
	multi_item_check.items = [_content(item_a, 1), _content(item_b, 1)]
	var bare_player := TestPlayer.new()
	_check("required-item gate fails closed when the checked entity has no inventory",
		not multi_item_check.check(bare_player))
	_check("missing later requirement fails the gate", not multi_item_check.check(player))
	_check("failed multi-item gate preserves earlier required quantity", _quantity(inventory, item_a) == 2)
	inventory.add_item(item_b, 1)
	_check("complete multi-item gate succeeds", multi_item_check.check(player))
	_check("successful gate consumes each requested quantity once",
		_quantity(inventory, item_a) == 1 and _quantity(inventory, item_b) == 0)

	var duplicate_requirement := CheckItems.new()
	duplicate_requirement.items = [_content(item_a, 1), _content(item_a, 1)]
	_check("duplicate rows are aggregated before checking", not duplicate_requirement.check(player))
	_check("failed duplicate-row gate does not partially consume", _quantity(inventory, item_a) == 1)
	inventory.add_item(item_a, 1)
	_check("aggregated duplicate requirement succeeds when fully stocked", duplicate_requirement.check(player))
	_check("aggregated duplicate requirement consumes exactly the total", _quantity(inventory, item_a) == 0)

	var invalid_requirement := CheckItems.new()
	invalid_requirement.items = [_content(item_a, 0)]
	_check("non-positive configured quantity fails closed", not invalid_requirement.check(player))
	_check("invalid requirement does not mutate inventory", _quantity(inventory, item_a) == 0)
	_finish()


func _finish() -> void:
	print("CHECK_ITEMS_RESULT passed=", passed, " failed=", failures.size())
	if is_instance_valid(_test_inventory):
		_test_inventory.items.clear()
	if is_instance_valid(_test_player):
		_test_player.free()
	_test_inventory = null
	_test_player = null
	call_deferred("_quit_with_result")


func _quit_with_result() -> void:
	get_tree().quit(0 if failures.is_empty() else 2)
