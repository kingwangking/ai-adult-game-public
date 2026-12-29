extends Node
var passed := 0
var failed := 0
func check(label: String, value: bool) -> void:
	if value: passed += 1
	else:
		failed += 1
		push_error("TYPE_TEXT_FAIL " + label)
func _ready() -> void:
	var bindings := NPSStageTextBindings.new()
	var voice := AudioStreamWAV.new()
	voice.data = PackedByteArray([0, 0, 0, 0])
	bindings.entries = {"technical_line": {"source_sha256": "旧文本".sha256_text(), "translations": {"en": "Synthetic translation"}, "voices": {"en": voice}}}
	check("valid typed text bindings", bindings.validation_error().is_empty())
	var translated := bindings.resolve("technical_line", "旧文本", "en")
	check("second language bound", translated.text == "Synthetic translation" and translated.voice == voice and not translated.stale)
	var missing := bindings.resolve("technical_line", "旧文本", "de")
	check("missing locale uses original and silence", missing.text == "旧文本" and missing.voice == null)
	bindings.entries.technical_line.voices.zh = voice
	bindings.voice_locale = "zh"
	var mixed := bindings.resolve("technical_line", "旧文本", "en")
	check("subtitle and voice languages are independent", mixed.text == "Synthetic translation" and mixed.voice == voice and mixed.text_locale == "en" and mixed.voice_locale == "zh")
	bindings.voice_locale = ""
	var changed := bindings.resolve("technical_line", "更新后的文本", "en")
	check("source change invalidates translation and voice", changed.stale and changed.voice == null and changed.text == "更新后的文本")
	var catalog := Translation.new()
	catalog.locale = TranslationServer.get_locale()
	catalog.add_message(&"technical_line", &"Stale global translation")
	TranslationServer.add_translation(catalog)
	check("changed source does not silently use old global translation", bindings.resolve("technical_line", "新源文本").text == "新源文本")
	TranslationServer.remove_translation(catalog)
	check("legacy literal preserved", bindings.resolve("", "Literal", "en").text == "Literal")
	bindings.entries.technical_line.voices.en = "not-audio"
	check("bad voice rejected", bindings.validation_error() == "voice_invalid")
	print("TYPE_TEXT_BINDINGS_RESULT passed=", passed, " failed=", failed)
	get_tree().quit(0 if failed == 0 else 1)
