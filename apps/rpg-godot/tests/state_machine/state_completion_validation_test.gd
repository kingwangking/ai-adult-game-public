extends Node
## Focused regression for the exported State completion targets.

const STATE_SCRIPT = preload("res://scripts/state_machine/states/state.gd")
const STATE_INTERACT_SCRIPT = preload("res://scripts/state_machine/states/state_interact.gd")

var passed := 0
var failed := 0


func _ready() -> void:
	_run()
	print("STATE_COMPLETION_VALIDATION_RESULT passed=%d failed=%d" % [passed, failed])
	get_tree().quit(0 if failed == 0 else 1)


func _run() -> void:
	var source: State = STATE_SCRIPT.new()
	var base_target: State = STATE_SCRIPT.new()
	var subclass_target: State = STATE_INTERACT_SCRIPT.new()
	var freed_target: State = STATE_SCRIPT.new()
	var ordinary_node := Node.new()
	source.name = "CompletionSource"
	var properties: Array[Dictionary] = source.get_script().get_script_property_list()
	var property: Dictionary = {}
	for item in properties:
		if item.name == "on_completion":
			property = item
			break
	print("STATE_COMPLETION_PROPERTY type=%d hint=%d hint_string=%s usage=%d" % [
		property.get("type", -1), property.get("hint", -1), property.get("hint_string", ""), property.get("usage", -1)
	])
	check("on_completion retains its State inspector type metadata",
		property.get("type", -1) == TYPE_ARRAY
		and property.get("hint", -1) == PROPERTY_HINT_TYPE_STRING
		and property.get("hint_string", "") == "24/34:State"
		and property.get("usage", -1) == 4102)

	var valid_targets: Array[Node] = [base_target]
	source.on_completion = valid_targets
	check("base State target is accepted", source._on_completion_validation_error().is_empty())
	valid_targets = [subclass_target]
	source.on_completion = valid_targets
	check("State subclass target is accepted", source._on_completion_validation_error().is_empty())

	var invalid_targets: Array[Node] = [ordinary_node]
	source.on_completion = invalid_targets
	check("ordinary Node target is rejected", source._on_completion_validation_error().contains("non-State"))
	invalid_targets = [null]
	source.on_completion = invalid_targets
	check("missing target is rejected", source._on_completion_validation_error().contains("invalid on_completion"))
	invalid_targets = [freed_target]
	freed_target.free()
	source.on_completion = invalid_targets
	check("freed target is rejected", source._on_completion_validation_error().contains("invalid on_completion"))

	invalid_targets = [base_target, ordinary_node]
	source.on_completion = invalid_targets
	source._enable_on_completion(null)
	check("invalid mixed targets are rejected before any transition", not base_target.active)

	ordinary_node.free()
	base_target.free()
	subclass_target.free()
	source.free()
	properties.clear()


func check(label: String, condition: bool) -> void:
	if condition:
		passed += 1
		print("STATE_COMPLETION_VALIDATION_PASS ", label)
	else:
		failed += 1
		push_error("STATE_COMPLETION_VALIDATION_FAIL " + label)
