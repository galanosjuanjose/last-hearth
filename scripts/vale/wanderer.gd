extends Node2D

signal strike(reach: float, damage: int)
signal action_sound(cue: String)
signal notice(message: String)
signal fallen

const Mastery := preload("res://scripts/vale/mastery.gd")
const Knight := preload("res://scripts/vale/knight_art.gd")
const Weapon := preload("res://scripts/vale/weapon_art.gd")
const GROUND := 265.0
const STEPS := [Rect2(235, 244, 56, 21), Rect2(310, 221, 62, 44)]
const WALK := 149.0
var book: Mastery
var body := AnimatedSprite2D.new()
var gear := Weapon.new()
var face := 1
var health := 100
var stamina := 100.0
var vertical_speed := 0.0
var grounded := true
var action := "free"
var elapsed := 0.0
var duration := 0.0
var impacts := 0
var regen_delay := 0.0
var special := false

func _ready() -> void:
	body.sprite_frames = Knight.library()
	body.material = Knight.cloak(false)
	body.position.y = -48
	add_child(body)
	add_child(gear)
	body.play("idle")

func reset_at(x: float) -> void:
	position = Vector2(x, GROUND)
	health = 100
	stamina = 100
	action = "free"
	face = 1
	vertical_speed = 0
	grounded = true
	regen_delay = 0
	pose(0)

func tick(dt: float) -> void:
	var move := Input.get_axis("vale_left", "vale_right")
	if action == "free":
		if move:
			face = 1 if move > 0 else -1
		if Input.is_action_just_pressed("vale_roll"):
			begin("roll", 0.46, 23)
		elif Input.is_action_just_pressed("vale_parry"):
			begin("parry", 0.51, 15)
		elif Input.is_action_just_pressed("vale_attack"):
			attack(false)
		elif Input.is_action_just_pressed("vale_skill"):
			attack(true)
		elif grounded and Input.is_action_just_pressed("vale_jump"):
			vertical_speed = -265
			grounded = false
	var speed := move * WALK if action == "free" else 0.0
	if action == "roll" and elapsed < 0.36:
		speed = face * 255
	if action == "attack":
		var slot := book.equipped
		if slot == 1 and elapsed < Mastery.IMPACT[1]:
			speed = face * (130 if special else 65)
		if slot == 0 and special and elapsed < 0.42:
			speed = face * 78
	position.x = clampf(position.x + dt * speed, 22, 2070)
	var old_y := position.y
	vertical_speed += 680 * dt
	position.y += vertical_speed * dt
	grounded = false
	var floor_y := GROUND
	for step: Rect2 in STEPS:
		if position.x >= step.position.x and position.x <= step.end.x and old_y <= step.position.y + 0.1:
			floor_y = minf(floor_y, step.position.y)
	if vertical_speed >= 0 and position.y >= floor_y:
		position.y = floor_y
		vertical_speed = 0
		grounded = true
	if action != "free":
		elapsed += dt
		if action == "attack":
			deliver_hits()
		if elapsed >= duration:
			action = "free"
	regen_delay = maxf(0, regen_delay - dt)
	if regen_delay == 0 and action == "free":
		stamina = minf(100, stamina + 34 * dt)
	pose(move)

func begin(kind: String, length_sec: float, cost: float) -> bool:
	if stamina < cost:
		notice.emit("Catch your breath")
		return false
	stamina -= cost
	regen_delay = 0.4
	action = kind
	elapsed = 0
	duration = length_sec
	impacts = 0
	action_sound.emit(kind)
	return true

func attack(use_skill: bool) -> void:
	var slot := book.equipped
	if use_skill and book.rank_for(slot) < 2:
		notice.emit("%s unlocks at weapon rank II" % Mastery.TECHNIQUES[slot])
		return
	special = use_skill
	begin("attack", Mastery.DURATION[slot] + (0.20 if special else 0.0), Mastery.COST[slot] + (8 if special else 0))

func deliver_hits() -> void:
	var slot := book.equipped
	var count := (3 if special else 2) if slot == 0 else 1
	if impacts >= count or elapsed < Mastery.IMPACT[slot] + impacts * 0.14:
		return
	impacts += 1
	var damage: int = Mastery.DAMAGE[slot] + book.rank_for(slot) - 1
	if special and slot != 0:
		damage = roundi(damage * 1.55)
	strike.emit(Mastery.REACH[slot] + (18 if special else 0), damage)

func defend(damage: int, from_x: float) -> String:
	if action == "roll" and elapsed >= 0.035 and elapsed <= 0.32:
		return "dodged"
	if action == "parry" and elapsed >= 0.025 and elapsed <= 0.23 and (from_x - position.x) * face >= -3:
		action_sound.emit("deflect")
		return "parried"
	health = maxi(0, health - damage)
	begin("hurt", 0.35, 0)
	if health == 0:
		fallen.emit()
	return "hit"

func pose(move: float) -> void:
	body.flip_h = face < 0
	body.rotation = 0
	body.position = Vector2(0, -48)
	body.modulate = Color.WHITE
	gear.visible = action != "roll" and action != "hurt"
	gear.slot = book.equipped
	gear.scale.x = face
	gear.phase = elapsed / duration if action == "attack" else -1
	gear.guarded = action == "parry"
	gear.special = special
	gear.queue_redraw()
	match action:
		"roll":
			body.play("brace")
			# Rotate around the tucked body instead of the sheet's empty center.
			var angle := face * TAU * clampf(elapsed / 0.42, 0, 1)
			body.rotation = angle
			body.position = Vector2(0, -15) - Vector2(0, 33).rotated(angle)
		"parry":
			body.play("brace")
		"hurt":
			body.play("hurt")
			body.modulate = Color("#ffb6a2")
		"attack":
			body.play("thrust")
			body.frame = 1 if elapsed >= Mastery.IMPACT[book.equipped] else 0
		_:
			if not grounded:
				body.play("jump")
			elif move:
				body.play("run")
			else:
				body.play("idle")
