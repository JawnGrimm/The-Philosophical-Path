extends RefCounted

const FRAME_SIZE := Vector2i(32, 32)
const FRAME_COUNT := 12
const ANIMATION_FPS := 8.0

static func configure(sprite: AnimatedSprite2D, character_key: String) -> void:
	var frames := SpriteFrames.new()
	_add_sheet_animation(frames, "idle", "res://assets/characters/%s_idle.png" % character_key)
	_add_sheet_animation(frames, "walk", "res://assets/characters/%s_walk.png" % character_key)
	sprite.sprite_frames = frames
	sprite.animation = "idle"
	sprite.position = Vector2(0.0, -14.0)
	sprite.play("idle")

static func _add_sheet_animation(frames: SpriteFrames, animation_name: String, texture_path: String) -> void:
	var sheet := load(texture_path) as Texture2D
	if sheet == null:
		push_warning("Character animation sheet not found: %s" % texture_path)
		return
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, ANIMATION_FPS)
	frames.set_animation_loop(animation_name, true)
	for frame_index in FRAME_COUNT:
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = sheet
		atlas_frame.region = Rect2(
			Vector2(FRAME_SIZE.x * frame_index, 0),
			Vector2(FRAME_SIZE)
		)
		frames.add_frame(animation_name, atlas_frame)
