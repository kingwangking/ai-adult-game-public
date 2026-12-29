class_name CheckItems
extends Check

@export var items: Array[ContentItem] ## Verify whether the required items are present in the entity's inventory.
@export var remove_items := true ## Remove the items from the inventory after a successful validation.

func check(on = null) -> bool:
	if items.size() <= 0:
		return true
	if on == null:
		return false
	var inventory: Inventory = Globals.get_node_inventory(on)
	if inventory == null:
		return false
	var required_by_item: Dictionary = {}
	for content: ContentItem in items:
		if content == null or content.item == null or content.quantity <= 0:
			return false
		var item_key := content.item.resource_path
		if item_key.is_empty():
			item_key = "instance:%d" % content.item.get_instance_id()
		if not required_by_item.has(item_key):
			required_by_item[item_key] = {"item": content.item, "quantity": 0}
		required_by_item[item_key]["quantity"] = int(required_by_item[item_key]["quantity"]) + content.quantity
	# Validate the full aggregated set before consuming any required stack.
	for requirement: Dictionary in required_by_item.values():
		if inventory.find_item_index_by_resource(requirement["item"], int(requirement["quantity"])) < 0:
			return false
	if remove_items:
		for requirement: Dictionary in required_by_item.values():
			inventory.remove_item_resource(requirement["item"], int(requirement["quantity"]))
	return true
