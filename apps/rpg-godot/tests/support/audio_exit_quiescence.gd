extends RefCounted
## Test-only audio shutdown: stop players before exit and let the mixer release playback references.

static func stop_and_drain(tree: SceneTree) -> void:
	for node in tree.root.find_children("*", "Node", true, false):
		if node is AudioStreamPlayer:
			var player := node as AudioStreamPlayer
			player.stop()
			player.stream = null
		elif node is AudioStreamPlayer2D:
			var player_2d := node as AudioStreamPlayer2D
			player_2d.stop()
			player_2d.stream = null
		elif node is AudioStreamPlayer3D:
			var player_3d := node as AudioStreamPlayer3D
			player_3d.stop()
			player_3d.stream = null
	await tree.process_frame
	await tree.create_timer(0.25).timeout
