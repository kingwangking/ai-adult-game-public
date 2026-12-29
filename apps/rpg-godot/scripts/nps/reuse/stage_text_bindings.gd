class_name NPSStageTextBindings
extends Resource
## Stable IDs share Godot translations; optional local overrides/voice are source-bound.
@export var entries: Dictionary = {}
## Empty follows subtitle locale; an authored voice language may differ.
@export var voice_locale := ""

func resolve(text_id: String, source: String, locale: String = "") -> Dictionary:
	var language := locale if not locale.is_empty() else TranslationServer.get_locale()
	var entry: Dictionary = entries.get(text_id, {})
	var source_hash := source.sha256_text()
	var stale := not entry.is_empty() and str(entry.get("source_sha256", "")) != source_hash
	var translated := TranslationServer.translate(StringName(text_id)) if not text_id.is_empty() and language == TranslationServer.get_locale() else StringName("")
	var text := source if stale or translated.is_empty() or String(translated) == text_id else String(translated)
	var translations: Dictionary = entry.get("translations", {})
	var voices: Dictionary = entry.get("voices", {})
	if not stale and translations.has(language):
		text = str(translations[language])
	var audio_language := voice_locale if not voice_locale.is_empty() else language
	var voice: AudioStream = voices.get(audio_language) as AudioStream if not stale else null
	return {"text": text, "voice": voice, "stale": stale, "text_id": text_id, "source_sha256": source_hash, "text_locale": language, "voice_locale": audio_language}

func validation_error() -> String:
	for id: Variant in entries:
		if not id is String or not id.is_valid_identifier() or not entries[id] is Dictionary:
			return "text_entry_invalid"
		var entry: Dictionary = entries[id]
		if not entry.get("translations", {}) is Dictionary or not entry.get("voices", {}) is Dictionary:
			return "text_locale_bindings_invalid"
		for value: Variant in entry.get("translations", {}).values():
			if not value is String or value.is_empty():
				return "translation_invalid"
		for value: Variant in entry.get("voices", {}).values():
			if value != null and not value is AudioStream:
				return "voice_invalid"
	return ""
