class_name FRMCaixiaCueAudio
extends RefCounted
## Procedural, local-only accents for the existing Caixia NPS cue IDs.
## The waveforms are generated from code; no recorded or third-party audio is used.

static func category_for(cue_id: String) -> String:
	var cue := cue_id.to_lower()
	if cue.contains("warning") or cue.contains("firelight") or cue.contains("alarm"):
		return "alarm"
	if cue.contains("trap") or cue.contains("hall_falls") or cue.contains("collapse") or cue.contains("tremor"):
		return "impact"
	if cue.contains("shield"):
		return "shield"
	if cue.contains("death_contract"):
		return "contract"
	if cue.contains("rumor"):
		return "rumor"
	if cue.contains("talisman") or cue.contains("gray"):
		return "flight"
	if cue.contains("forest_signal") or cue.contains("captures") or cue.contains("goldlight") or cue.contains("jia_falls"):
		return "combat"
	if cue.contains("route") or cue.contains("peak_entry") or cue.contains("li_report") or cue.contains("withdrawal") or cue.contains("rumor"):
		return "movement"
	return "soft"

static func build_accent(cue_id: String, sample_rate: int) -> AudioStreamWAV:
	if sample_rate < 8000 or sample_rate > 48000 or cue_id.is_empty():
		return null
	var category := category_for(cue_id)
	var duration := _duration_for(category)
	var frame_count := maxi(1, int(sample_rate * duration))
	var pcm := PackedByteArray()
	pcm.resize(frame_count * 2)
	var noise_seed := 41291
	for frame in range(frame_count):
		var time := float(frame) / float(sample_rate)
		var progress := time / duration
		var attack := minf(1.0, time / 0.012)
		var release := minf(1.0, (duration - time) / 0.045)
		var envelope := attack * release
		var sample_value := 0.0
		match category:
			"alarm":
				var pulse := 0.55 + 0.45 * sin(TAU * 3.0 * time)
				sample_value = (sin(TAU * 740.0 * time) * 0.14 + sin(TAU * 988.0 * time) * 0.07) * pulse
			"impact":
				noise_seed = (noise_seed * 1664525 + 1013904223) & 0x7fffffff
				var noise := float(noise_seed & 0xffff) / 32767.5 - 1.0
				sample_value = (sin(TAU * 67.0 * time) * 0.22 + noise * 0.13) * exp(-time * 9.0)
			"shield":
				sample_value = (sin(TAU * 523.25 * time) * 0.12
					+ sin(TAU * 784.0 * time) * 0.075
					+ sin(TAU * 1174.7 * time) * 0.035) * exp(-time * 3.7)
			"contract":
				var slow_beat := 0.65 + 0.35 * sin(TAU * 1.15 * time)
				sample_value = (sin(TAU * 65.41 * time) * 0.19 + sin(TAU * 98.0 * time) * 0.07) * slow_beat
			"rumor":
				noise_seed = (noise_seed * 1664525 + 1013904223) & 0x7fffffff
				var air := float(noise_seed & 0xffff) / 32767.5 - 1.0
				sample_value = air * 0.11 + sin(TAU * 220.0 * time) * 0.035
			"flight":
				var start_frequency := 1120.0
				var end_frequency := 430.0
				var slope := end_frequency - start_frequency
				var phase := TAU * (start_frequency * time + 0.5 * slope * time * time / duration)
				sample_value = sin(phase) * 0.15 + sin(phase * 2.01) * 0.035
			"combat":
				var glint := sin(TAU * 659.25 * time) * exp(-time * 5.0)
				sample_value = sin(TAU * 92.5 * time) * 0.19 * exp(-time * 7.0) + glint * 0.08
			"movement":
				var step_one := exp(-maxf(0.0, time - 0.015) * 34.0)
				var step_two := exp(-maxf(0.0, time - 0.14) * 34.0) if time >= 0.14 else 0.0
				sample_value = (step_one + step_two) * sin(TAU * 146.8 * time) * 0.12
			_:
				sample_value = (sin(TAU * 587.3 * time) * 0.09 + sin(TAU * 880.0 * time) * 0.025) * exp(-time * 6.0)
		var shaping := envelope
		if category == "alarm":
			shaping *= 1.0 - progress * 0.28
		pcm.encode_s16(frame * 2, int(clampf(sample_value * shaping, -0.75, 0.75) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
	stream.data = pcm
	return stream

static func _duration_for(category: String) -> float:
	match category:
		"alarm": return 0.34
		"impact": return 0.29
		"shield": return 0.32
		"contract": return 0.52
		"rumor": return 0.46
		"flight": return 0.27
		"combat": return 0.31
		"movement": return 0.24
		_: return 0.20
