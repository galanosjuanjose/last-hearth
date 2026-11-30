extends RefCounted

const STRIPS := {
	"Idle": preload("res://assets/Terrible Knight/Spritesheets/player-Idle.png"),
	"Run": preload("res://assets/Terrible Knight/Spritesheets/player-Run.png"),
	"Jump": preload("res://assets/Terrible Knight/Spritesheets/player-Jump.png"),
	"Crouch": preload("res://assets/Terrible Knight/Spritesheets/player-Crouch.png"),
	"Hurt": preload("res://assets/Terrible Knight/Spritesheets/player-Hurt.png"),
	"AttackSide": preload("res://assets/Terrible Knight/Spritesheets/player-AttackSide.png"),
	"Sword Slash": preload("res://assets/Terrible Knight/Spritesheets/player-Sword Slash.png")
}
static var frames: SpriteFrames

static func cloak(hollow: bool) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/vale/cloak.gdshader")
	material.set_shader_parameter("hollow", hollow)
	return material

static func library() -> SpriteFrames:
	if frames != null:
		return frames
	frames = SpriteFrames.new()
	add_strip("idle", "Idle", 7, true)
	add_strip("run", "Run", 17, true)
	add_strip("jump", "Jump", 9, false)
	add_strip("brace", "Crouch", 12, false)
	add_strip("hurt", "Hurt", 12, false)
	add_strip("thrust", "AttackSide", 8, false)
	add_strip("swing", "Sword Slash", 12, false)
	return frames

static func add_strip(key: String, file: String, fps: float, repeats: bool) -> void:
	var sheet: Texture2D = STRIPS[file]
	frames.add_animation(key)
	frames.set_animation_speed(key, fps)
	frames.set_animation_loop(key, repeats)
	for index in range(sheet.get_width() / 128):
		var frame := AtlasTexture.new()
		frame.atlas = sheet
		frame.region = Rect2(index * 128, 0, 128, 96)
		frames.add_frame(key, frame)
