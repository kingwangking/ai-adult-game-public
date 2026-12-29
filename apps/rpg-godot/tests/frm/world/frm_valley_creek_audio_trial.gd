extends Node
## Focused lifecycle check for the optional private creek ambience.

const MAP_ART := preload("res://scripts/frm/frm_map_art.gd")

func _ready() -> void:
	call_deferred("_run")

func _run() -> void:
	var art: Variant = MAP_ART.new()
	add_child(art)
	await get_tree().process_frame
	var player := art.get_node_or_null("ValleyCreekAmbienceTrial") as AudioStreamPlayer
	var enabled := OS.get_environment("FRM_VALLEY_CREEK_AUDIO_TRIAL") == "1"
	var expected_loaded := enabled and OS.get_environment("FRM_CREEK_EXPECT_REJECTED") != "1"
	var ok := (player != null) == expected_loaded
	art.map_id = "frm_map_shenshou_valley"
	await get_tree().process_frame
	if expected_loaded:
		ok = ok and player.playing and player.stream is AudioStreamWAV
		ok = ok and (player.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD
	art.map_id = "frm_map_rural_village"
	await get_tree().create_timer(0.35).timeout
	if expected_loaded:
		ok = ok and not player.playing
	art.map_id = "frm_map_shenshou_valley"
	await get_tree().process_frame
	if expected_loaded:
		ok = ok and player.playing
	print("FRM_VALLEY_CREEK_AUDIO_RESULT status=%s enabled=%s loaded=%s" % ["PASS" if ok else "FAIL", enabled, player != null])
	art.queue_free()
	get_tree().quit(0 if ok else 2)
