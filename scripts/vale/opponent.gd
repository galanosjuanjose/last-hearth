extends Node2D

signal incoming(damage: int, origin: float)
signal defeated
signal cue(sound_name: String)

const Knight := preload("res://scripts/vale/knight_art.gd")
const GIANT_FRAMES := preload("res://assets/animations/enemy_frames.tres")
var giant := false
var active := false
var home_x := 0.0
var boundary := Vector2.ZERO
var health := 0
var maximum := 0
var phase := "idle"
var timer := 0.0
var windup := 0.0
var pattern := 0
var face := -1
var flash := 0.0
var body := AnimatedSprite2D.new()

func setup(is_giant: bool, start: float, limits: Vector2) -> void:
	giant = is_giant
	home_x = start
	boundary = limits
	maximum = 156 if giant else 68
	body.sprite_frames = GIANT_FRAMES if giant else Knight.library()
	if not giant:
		body.material = Knight.cloak(true)
	add_child(body)
	reset()

func reset() -> void:
	position = Vector2(home_x, 265)
	health = maximum
	active = false
	phase = "idle"
	body.visible = true
	face = -1
	flash = 0
	pattern = 0
	animate()

func engage() -> void:
	reset()
	active = true
	phase = "approach"
	timer = 0.35

func tick(dt: float, target: Vector2) -> void:
	flash = maxf(0, flash-dt)
	if active:
		timer -= dt
		var distance := absf(target.x-position.x)
		match phase:
			"approach":
				face = 1 if target.x > position.x else -1
				if distance > (74 if giant else 34):
					position.x = clampf(position.x + face * (66 if giant else 91) * dt, boundary.x, boundary.y)
				elif timer <= 0:
					phase = "windup"
					pattern += 1
					windup = (1.0 if giant else 0.56) + (0.24 if pattern % 2 == 0 else 0.0)
					timer = windup
					cue.emit("tell")
			"windup":
				if timer <= 0:
					phase = "recover"
					timer = 1.2 if giant else 0.88
					var ahead := (target.x - position.x) * face
					if ahead >= -6 and ahead < (104 if giant else 53) and absf(target.y-position.y) < (80 if giant else 39):
						incoming.emit((32 if giant else 18) + (4 if pattern % 2 == 0 else 0), position.x)
			"recover", "stagger":
				if timer <= 0:
					phase = "approach"
	animate()

func stagger() -> void:
	phase = "stagger"
	timer = 1.65
	animate()

func hit(damage: int) -> void:
	if not active:
		return
	health = maxi(0, health - roundi(damage * (1.6 if phase == "stagger" else 1.0)))
	flash = 0.13
	if health == 0:
		active = false
		phase = "down"
		body.hide()
		defeated.emit()
	animate()

func animate() -> void:
	var clip := "idle"
	if phase == "windup" or phase == "recover":
		clip = "attack" if giant else "swing"
	elif phase == "approach" and not giant:
		clip = "run"
	elif phase == "stagger" and not giant:
		clip = "hurt"
	body.play(clip)
	if phase == "windup":
		body.pause()
		body.frame = 2 if giant else 1
	elif phase == "recover":
		body.frame = mini(3 + int(((1.2 if giant else 0.88) - timer) * 10), body.sprite_frames.get_frame_count(clip) - 1)
	body.flip_h = (face > 0) if giant else (face < 0)
	body.position.y = (-82 if clip == "attack" else -69) if giant else -48
	body.modulate = Color("#a1aec7") if not giant else Color("#c8bddd")
	if phase == "windup" and timer < 0.22:
		body.modulate = Color("#ffdf9d")
	if flash > 0 or phase == "stagger":
		body.modulate = Color("#a4e5fc")
	queue_redraw()

func _draw() -> void:
	if phase == "down":
		return
	var y := -143 if giant else -58
	if phase == "windup":
		var fill := 1.0 - timer / windup
		draw_arc(Vector2(0,y), 8, -PI/2, TAU-PI/2, 20, Color("#30243c"), 3)
		draw_arc(Vector2(0,y), 8, -PI/2, -PI/2 + TAU * maxf(0.001,fill), 20, Color("#ffd083"), 2)
		if timer < 0.22:
			draw_circle(Vector2(0,y), 4, Color("#fff1c6"))
	elif phase == "stagger":
		draw_arc(Vector2(0,y), 6, 0, TAU, 4, Color("#99d8fb"), 2)
