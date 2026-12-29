class_name FRMArtFrames
extends Resource
## SpriteFrames is the atlas recipe; every output frame binds the verified image.
@export var source: FRMArtSource
@export var schema_version := 1
@export var frames: SpriteFrames
@export var frame_size := Vector2i.ZERO
@export var required_animations: Dictionary[StringName, int] = {}
@export var default_animation: StringName = &""
@export var direction_animations: Dictionary[StringName, StringName] = {}
@export var mirrored_directions: Array[StringName] = []

func validation_error() -> String:
	if schema_version != 1: return "schema_version_unsupported"
	if source == null: return "source_missing"
	var source_error := source.validation_error()
	if not source_error.is_empty(): return "source:" + source_error
	if frames == null: return "frames_missing"
	if frame_size.x <= 0 or frame_size.y <= 0: return "frame_size_invalid"
	if required_animations.is_empty(): return "required_animations_missing"
	if not required_animations.has(default_animation): return "default_animation_invalid"
	for direction: StringName in direction_animations:
		if direction not in [&"up", &"down", &"left", &"right"] \
			or not required_animations.has(direction_animations[direction]): return "direction_animation_invalid"
	for direction: StringName in mirrored_directions:
		if not direction_animations.has(direction): return "mirrored_direction_invalid"
	for animation: StringName in required_animations:
		if required_animations[animation] < 1 or not frames.has_animation(animation) \
			or frames.get_frame_count(animation) != required_animations[animation]:
			return "animation_count_invalid:" + String(animation)
	# Validate all animations, including those not selected by the consumer.
	for animation: StringName in frames.get_animation_names():
		if not is_finite(frames.get_animation_speed(animation)) or frames.get_animation_speed(animation) <= 0:
			return "animation_speed_invalid:" + String(animation)
		for index in range(frames.get_frame_count(animation)):
			var atlas := frames.get_frame_texture(animation, index) as AtlasTexture
			if atlas == null or not atlas.region.position.is_finite() or not atlas.region.size.is_finite() \
				or atlas.region.size.x <= 0 or atlas.region.size.y <= 0 \
				or not Rect2(Vector2.ZERO, Vector2(source.source_size)).encloses(atlas.region) \
				or not atlas.margin.position.is_finite() or not atlas.margin.size.is_finite() \
				or atlas.margin.position.x < 0 or atlas.margin.position.y < 0 \
				or atlas.margin.size.x < atlas.margin.position.x or atlas.margin.size.y < atlas.margin.position.y \
				or atlas.get_size() != Vector2(frame_size):
				return "atlas_invalid:%s:%s" % [animation, index]
			if not is_finite(frames.get_frame_duration(animation, index)) or frames.get_frame_duration(animation, index) <= 0:
				return "frame_duration_invalid:%s:%s" % [animation, index]
	return ""

func make_verified_frames(texture: Texture2D) -> SpriteFrames:
	if texture == null or not validation_error().is_empty() or texture.get_size() != Vector2(source.source_size):
		return null
	var result := frames.duplicate(true) as SpriteFrames
	for animation: StringName in result.get_animation_names():
		for index in range(result.get_frame_count(animation)):
			var atlas := (frames.get_frame_texture(animation, index) as AtlasTexture).duplicate() as AtlasTexture
			atlas.atlas = texture
			result.set_frame(animation, index, atlas, frames.get_frame_duration(animation, index))
	return result

func load_enabled_frames() -> SpriteFrames:
	return make_verified_frames(source.load_enabled_texture()) if validation_error().is_empty() else null

static func direction_key(direction: Vector2) -> StringName:
	if absf(direction.x) > absf(direction.y): return &"right" if direction.x > 0 else &"left"
	return &"up" if direction.y < 0 else &"down"
