extends Node
## Briefly frames the existing inn and road on Qingniu Town entry, then returns focus to Han.

const ARRIVAL_CAMERA_OFFSET := Vector2(64.0, 0.0)
const ARRIVAL_REVEAL_SECONDS := 1.2


func _ready() -> void:
	var level := get_parent()
	if level.has_signal("campaign_world_initialized"):
		if bool(level.get("_campaign_world_initialized")):
			call_deferred("_play_arrival_reveal")
		else:
			level.connect("campaign_world_initialized", Callable(self, "_play_arrival_reveal"), CONNECT_ONE_SHOT)
	else:
		call_deferred("_play_arrival_reveal")


func _play_arrival_reveal() -> void:
	var camera := get_parent().get_node_or_null("GameCamera2D") as Camera2D
	if camera == null:
		return
	var settled_offset := camera.offset
	camera.offset = ARRIVAL_CAMERA_OFFSET
	var reveal := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	reveal.tween_property(camera, "offset", settled_offset, ARRIVAL_REVEAL_SECONDS)
