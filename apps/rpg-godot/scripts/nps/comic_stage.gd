extends NPSStage
## Three separately inspectable panels, not a replaceable background.
@onready var detail: Label = $Detail
@onready var inspect: Button = $Inspect
@onready var next: Button = $Next
var inspected: bool = false

func _ready() -> void:
    inspect.pressed.connect(_inspect)
    next.pressed.connect(_next)

func play_stage() -> void:
    super.play_stage()
    cue_reached.emit("panels_open", token)

func _inspect() -> void:
    if state != "playing":
        return
    inspected = true
    detail.text = "第三格门上的纹章，与你刚才看见的朱印相似。"
    interaction_requested.emit("inspect_panel_three", "第三格纹章", token)

func _next() -> void:
    finish_stage()
