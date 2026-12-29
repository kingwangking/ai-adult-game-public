class_name DataItem
extends Resource

@export var icon: AtlasTexture ## The icon of the item.
@export_multiline var description := "" ## Player-facing item notes shown in the reusable inventory.
@export var hide_from_inventory := false ## If true, this item will not be shown in the inventory.
@export_range(0, 100, 1) var health_restore := 0 ## Host-authorized fixed HP restoration for consumable items.
