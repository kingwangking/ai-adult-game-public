extends NPSStage

func prepare(context: Dictionary, _media: Resource, _checkpoint: Dictionary) -> void:
	token = str(context.get("token", ""))
	state = "preparing"
	# Deterministic negative fixture: no ready signal. Conductor must time out.
