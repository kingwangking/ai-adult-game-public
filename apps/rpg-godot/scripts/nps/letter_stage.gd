extends NPSStage
## Inspectable genuine Chinese semantics, not a background texture.
@onready var words: Label = $Words
@onready var inspect: Button = $Inspect
@onready var next: Button = $Next
var inspected: bool = false

func _ready() -> void:
    inspect.pressed.connect(_inspect)
    next.pressed.connect(_next)

func play_stage() -> void:
    super.play_stage()
    cue_reached.emit("letter_visible", token)

func _inspect() -> void:
    if state != "playing":
        return
    inspected = true
    words.text = "旧信上有一枚‘听’字朱印。\n你认出它与钟楼纹路相同。"
    interaction_requested.emit("inspect_seal", "朱印文字", token)

func _next() -> void:
    finish_stage()
