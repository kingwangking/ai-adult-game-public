extends NPSStage
## Personal choice is authored and limited to one NPC, NOT global Canon.
@onready var ask: Button = $Ask
@onready var keep: Button = $Keep
@onready var silent: Button = $Silent

func _ready() -> void:
    ask.pressed.connect(func() -> void: _choose("ask"))
    keep.pressed.connect(func() -> void: _choose("keep"))
    silent.pressed.connect(func() -> void: _choose("silent"))

func _choose(value: String) -> void:
    if state != "playing":
        return
    interaction_requested.emit("personal_reply", value, token)
    finish_stage()
