extends Resource
class_name DataPlayer

@export var position = Vector2.ZERO
@export var facing = Vector2.ZERO
@export var hp: int
@export var max_hp: int
@export var inventory: Array[ContentItem] = []
@export var equipped: int
## Backward-compatible equipment snapshot. Older saves leave this null and keep
## the weapon authored on the Player scene.
@export var equipped_weapon: DataWeapon = null
## Persistent progression for authored quest rewards, distinct from animation.
@export var experience: int = 0
## Local game-adaptation cultivation resources. Values are balance tuning,
## not source-backed measurements; legacy saves receive safe defaults.
@export_range(0.0, 100.0) var mana: float = 100.0
@export_range(1.0, 100.0) var max_mana: float = 100.0
@export_range(0.0, 100.0) var stamina: float = 100.0
@export_range(1.0, 100.0) var max_stamina: float = 100.0
