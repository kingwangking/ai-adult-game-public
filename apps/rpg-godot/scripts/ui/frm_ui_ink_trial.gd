extends RefCounted
## Private UI art trial. The textures are deliberately absent from source exports.

const ROOT := "internal_art/ui-kit-ink-dot01"
const SOURCE_SHA := "ca79cc2e763f9033134072b84e59c06f93d0b4ee34452539de4724d71482bf02"
const EXPECTED_ASSETS := {
	"outputs/paper_panel.png": "6337f1ef77923b0474a8db809f4c812aa0b80e8641647efd8718a31a9c1da98c",
	"outputs/paper_compact.png": "c3d2ed8824bd5e8408baaa325e7a9c945bf770f1199e519e6292b0e9f2966716",
	"outputs/paper_inset.png": "151c15130f5e9f28c83b4dda62150900e0cb158b08d8e9dd8b7c7f11d994edef",
	"outputs/icon_socket.png": "3b7baec133329349fdf15b4cc8e2b9cb60414746df8a402ef3e39f4053bd7350",
	"outputs/button_normal.png": "768a896e57fdae0dcdf5e6a28f4e5dd0aadc73ae286825bdd6d8022c9a8e6b71",
	"outputs/button_hover.png": "58c467c4327e7b3dbafa972f873df134679225c015f5e352c9a6363ecab71285",
	"outputs/button_pressed.png": "5bef43a1a88f24c245ad489965ef1c769640d0263b95b627d9d8ed0d35a299b4",
	"outputs/button_disabled.png": "14e3ac8fb0a4fc5adbc42c96fc16c312e1a947bca6db918924d03fcb37040995",
	"outputs/button_focus.png": "03d21a886a6dd9800827071f4a67259bd7ddc05f33158a04973f65b04f07a2a0",
	"outputs/button_compact_normal.png": "599ac90e902fd285a314b017932c0b68a3799abba44dec6f2920274983ef0596",
	"outputs/button_compact_hover.png": "f4e809ec1c1ecd8ce73e1c55a91aea33b350d1b96397e503405d93f41986ccba",
	"outputs/button_compact_pressed.png": "da780f49d6f97447c77e0cdc92d2c3a0179bc1228bd520eedd48149313fda8a9",
	"outputs/button_compact_disabled.png": "e175a8aadb57bf0a7465bce840c09620481b1160f2da2fb9bcea4e63e107f1a3",
	"outputs/button_compact_focus.png": "6cffb269a1854b7c7b97e005a018393088023fd7e9d57dba1109b9eaad6b99c9",
}
const INK := Color("253a35")
static var _textures: Dictionary = {}
static var _checked := false


static func enabled() -> bool:
	if OS.get_environment("FRM_UI_INK_ART_TRIAL") != "1":
		return false
	if _checked:
		return not _textures.is_empty()
	_checked = true
	var base := OS.get_executable_path().get_base_dir().path_join(ROOT)
	var manifest_path := base.path_join("Manifest.json")
	if not FileAccess.file_exists(manifest_path):
		print("FRM_UI_INK_TRIAL_DISABLED reason=manifest_missing")
		return false
	var manifest: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	if not manifest is Dictionary or manifest.get("source", {}).get("sha256", "") != SOURCE_SHA:
		print("FRM_UI_INK_TRIAL_DISABLED reason=manifest_source_mismatch")
		return false
	var loaded: Dictionary = {}
	if manifest.get("assets", []).size() != EXPECTED_ASSETS.size():
		print("FRM_UI_INK_TRIAL_DISABLED reason=incomplete_manifest")
		return false
	for asset in manifest.get("assets", []):
		var relative_path := String(asset.get("file", ""))
		if not EXPECTED_ASSETS.has(relative_path) or asset.get("sha256", "") != EXPECTED_ASSETS[relative_path]:
			print("FRM_UI_INK_TRIAL_DISABLED reason=asset_manifest_mismatch")
			return false
		var path := base.path_join(relative_path)
		if not FileAccess.file_exists(path) or FileAccess.get_sha256(path).to_lower() != EXPECTED_ASSETS[relative_path]:
			print("FRM_UI_INK_TRIAL_DISABLED reason=asset_sha_mismatch")
			return false
		var image := Image.new()
		if image.load(path) != OK or image.get_size() != Vector2i(asset.get("dimensions", [0, 0])[0], asset.get("dimensions", [0, 0])[1]):
			print("FRM_UI_INK_TRIAL_DISABLED reason=asset_decode_or_size")
			return false
		loaded[String(asset.get("file", "")).get_file().get_basename()] = ImageTexture.create_from_image(image)
	if loaded.size() != 14:
		print("FRM_UI_INK_TRIAL_DISABLED reason=incomplete_kit")
		return false
	_textures = loaded
	print("FRM_UI_INK_TRIAL_ACTIVE source_sha256=%s scope=ART_PROVISIONAL/INTERNAL_DEBUG_TRIAL" % SOURCE_SHA)
	return true


static func panel(compact := false) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = _textures["paper_compact" if compact else "paper_panel"]
	style.texture_margin_left = 6 if compact else 12
	style.texture_margin_top = 8 if compact else 16
	style.texture_margin_right = 6 if compact else 12
	style.texture_margin_bottom = 12 if compact else 24
	style.content_margin_left = 8 if compact else 16
	style.content_margin_top = 5 if compact else 8
	style.content_margin_right = 8 if compact else 16
	style.content_margin_bottom = 5 if compact else 8
	return style


static func button_style(state: String, compact := false) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = _textures[("button_compact_" if compact else "button_") + state]
	style.texture_margin_left = 12 if compact else 22
	style.texture_margin_top = 4 if compact else 9
	style.texture_margin_right = 12 if compact else 22
	style.texture_margin_bottom = 4 if compact else 9
	style.content_margin_left = 8
	style.content_margin_top = 3 if compact else 5
	style.content_margin_right = 8
	style.content_margin_bottom = 3 if compact else 5
	return style


static func apply_button(button: Button, compact := false) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, button_style(state, compact))
	# The old focus box has an opaque dark center and hides ink text on paper.
	# Draw a strong native ring over the art without covering the live label.
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color.TRANSPARENT
	focus.draw_center = false
	focus.border_width_left = 3
	focus.border_width_top = 3
	focus.border_width_right = 3
	focus.border_width_bottom = 3
	focus.border_color = Color("2f7367")
	button.add_theme_stylebox_override("focus", focus)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
		button.add_theme_color_override(state, INK if state != "font_disabled_color" else Color("6b756d"))
