extends Node2D

const UI := preload("res://scripts/vale/interface.gd")
const Mastery := preload("res://scripts/vale/mastery.gd")
const Hero := preload("res://scripts/vale/wanderer.gd")
const Foe := preload("res://scripts/vale/opponent.gd")
const Terrace := preload("res://scripts/vale/terrace.gd")
const Props := preload("res://scripts/vale/practice_props.gd")
const HUD := preload("res://scripts/vale/hud.gd")
const Sounds := preload("res://scripts/vale/sound.gd")
const BACK := preload("res://assets/vale/ashen_vale.png")
const NAMES := ["Hollow Duelist", "Cairn Warden"]
const LIMITS := [Vector2(900,1440),Vector2(1450,2088)]
const STONES := [945,1488]
const HOMES := [1195,1815]
var book := Mastery.new()
var hero := Hero.new()
var foes: Array[Foe] = []
var props := Props.new()
var world := Node2D.new()
var backdrop := Sprite2D.new()
var hud := HUD.new()
var sound := Sounds.new()
var overlay: Control
var help: Control
var overlay_mode := ""
var duel := -1
var victories: Array[bool] = [false,false]
var camera_x := 0.0

func _ready() -> void:
	book.read_save()
	backdrop.texture = BACK
	backdrop.centered = false
	backdrop.scale = Vector2(1490,820) / BACK.get_size()
	add_child(backdrop)
	world.scale = Vector2(2,2)
	add_child(world)
	world.add_child(Terrace.new())
	world.add_child(props)
	for i in 2:
		var foe := Foe.new()
		world.add_child(foe)
		foe.setup(i == 1,HOMES[i],LIMITS[i])
		foe.incoming.connect(enemy_strike)
		foe.defeated.connect(win.bind(i))
		foe.cue.connect(sound.play)
		foes.append(foe)
	hero.book = book
	world.add_child(hero)
	hero.reset_at(171)
	hero.strike.connect(player_strike)
	hero.action_sound.connect(sound.play)
	hero.notice.connect(hud.message)
	hero.fallen.connect(fall)
	add_child(sound)
	add_child(hud)
	refresh_hud()

func _physics_process(dt: float) -> void:
	if is_instance_valid(overlay):
		return
	hero.tick(dt)
	if duel >= 0 and not in_arena(duel):
		foes[duel].reset()
		duel = -1
		hud.message("You left the trial")
	for foe in foes:
		foe.tick(dt,hero.position)
	if hero.health > 0 and hero.action == "free":
		if Input.is_action_just_pressed("vale_interact"):
			interact()
		if near_rack():
			for i in 3:
				if Input.is_action_just_pressed("vale_weapon_%d" % i):
					equip(i)
	camera_x = lerpf(camera_x,clampf(hero.position.x-295,0,1470),1-exp(-7*dt))
	world.position.x = -roundf(camera_x)*2
	backdrop.position = Vector2(-roundf(camera_x*0.13),-50)
	hud.tick(dt)
	refresh_hud()

func in_arena(index: int) -> bool:
	return hero.position.x >= LIMITS[index].x and hero.position.x <= LIMITS[index].y

func near_rack() -> bool:
	return absf(hero.position.x-591) <= 74

func equip(slot: int) -> void:
	book.equipped = slot
	book.save()
	hero.pose(0)
	sound.play("parry")
	hud.message("%s   ·   %s" % [Mastery.NAMES[slot],Mastery.NOTES[slot]])

func interact() -> void:
	if absf(hero.position.x-115) < 76:
		hero.health = 100
		hero.stamina = 100
		sound.play("rest")
		hud.message("Rested at the Hearthfire")
	elif duel < 0:
		for i in 2:
			if in_arena(i) and (absf(hero.position.x-STONES[i]) < 74 or absf(hero.position.x-HOMES[i]) < 84):
				duel = i
				foes[i].engage()
				hud.message("%s rises" % NAMES[i])
				return

func can_reach(x: float, y: float, reach: float, width: float, height: float) -> bool:
	var ahead := (x-hero.position.x)*hero.face
	var hand_y := hero.position.y - 23
	return ahead >= -width and ahead <= reach+width and hand_y >= y-height and hand_y <= y+2

func player_strike(reach: float, damage: int) -> void:
	if can_reach(735,265,reach,9,51):
		props.recoil = 0.3
		sound.play("impact")
		gain(2)
		show_hit(735, 208, damage)
	elif duel >= 0:
		var foe := foes[duel]
		if can_reach(foe.position.x,foe.position.y,reach,22 if foe.giant else 10,119 if foe.giant else 44):
			sound.play("impact")
			gain(4)
			var before := foe.health
			foe.hit(damage)
			show_hit(foe.position.x, foe.position.y - (130 if foe.giant else 48), before - foe.health)

func show_hit(x: float, y: float, amount: int) -> void:
	var mark := UI.label(world, str(amount), x-18, y-10, 36, 20, 14, UI.GOLD)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.add_theme_constant_override("outline_size", 3)
	mark.add_theme_color_override("font_outline_color", Color("#171321"))
	var drift := mark.create_tween().set_parallel(true)
	drift.tween_property(mark,"position:y",y-28,0.48)
	drift.tween_property(mark,"modulate:a",0.0,0.32).set_delay(0.16)
	drift.chain().tween_callback(mark.queue_free)

func gain(points: int) -> void:
	if book.award(points):
		sound.play("rank")
		var rank := book.rank_for(book.equipped)
		hud.message("%s learned" % Mastery.TECHNIQUES[book.equipped] if rank == 2 else "%s mastery increased" % Mastery.NAMES[book.equipped])

func enemy_strike(damage: int, origin: float) -> void:
	var result := hero.defend(damage,origin)
	if result == "parried":
		foes[duel].stagger()
		gain(4)
		hud.message("Parried   ·   Strike while the guard is open")
	elif result == "dodged":
		hud.message("Evaded")

func win(index: int) -> void:
	victories[index] = true
	duel = -1
	sound.play("rank")
	hud.message("Both trials cleared" if victories.all(func(v: bool) -> bool: return v) else "%s defeated" % NAMES[index])

func fall() -> void:
	sound.play("hurt")
	open_overlay(true)

func refresh_hud() -> void:
	hud.update_player(hero.health,hero.stamina,book)
	if duel >= 0:
		hud.update_enemy(NAMES[duel],foes[duel].health,foes[duel].maximum)
	else:
		hud.enemy_panel.hide()
	var x := hero.position.x
	if x < 455:
		hud.area.text = "Hearthfire Terrace"
		hud.route.text = "Sanctuary     ·     Weapon yard  →"
		hud.hint.text = "E   Rest at the Hearthfire" if absf(x-115)<76 else "Cross the practice stones"
		hud.detail.text = "A / D   Move       W   Jump       Space   Roll       →   Follow the terrace to the weapon rack"
	elif x < 900:
		hud.area.text = "The Weapon Yard"
		hud.route.text = "Practice ground     ·     Dueling court  →"
		if near_rack():
			hud.hint.text = "Weapon rack"
			hud.detail.text = "1   Twin Blades       2   Ash Spear       3   Iron Maul       ·       Strike the dummy to the right"
		else:
			hud.hint.text = "Strike the training dummy" if x < 817 else "The dueling court lies ahead"
			hud.detail.text = "J   Attack       K   Parry       L   Technique at rank II       ·       1 / 2 / 3 at the weapon rack"
	else:
		var i := 0 if x < 1450 else 1
		hud.area.text = "The Dueling Court" if i == 0 else "Warden’s Hollow"
		hud.route.text = "Human trial     ·     Warden’s hollow  →" if i == 0 else "Colossus trial     ·     Weapon yard  ←"
		if duel >= 0:
			hud.hint.text = "Face the strike. Parry as the ring fills."
			hud.detail.text = "K   Parry       Space   Roll       J   Counterattack       ·       Leave the court to withdraw"
		elif in_arena(i) and (absf(x-STONES[i])<74 or absf(x-HOMES[i])<84):
			hud.hint.text = "E   %s the %s" % ["Challenge" if not victories[i] else "Rematch",NAMES[i]]
			hud.detail.text = "A quick blade and a short tell." if i == 0 else "A heavy swing with a long windup."
		else:
			hud.hint.text = "Approach the trial stone or the %s" % NAMES[i]
			hud.detail.text = "E   Challenge when close       ·       Esc   Return to the hearth"

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if is_instance_valid(help):
			close_help()
		elif overlay_mode == "pause":
			close_overlay()
		elif overlay_mode.is_empty():
			open_overlay(false)
		get_viewport().set_input_as_handled()

func open_overlay(dead: bool) -> void:
	overlay_mode = "fall" if dead else "pause"
	overlay = Control.new()
	overlay.size = Vector2(1280,720)
	add_child(overlay)
	world.process_mode = Node.PROCESS_MODE_DISABLED
	UI.rect(overlay,Rect2(0,0,1280,720),Color("#0b0b1bed"))
	UI.label(overlay,"A S H E N   V A L E",425,126,480,30,16,UI.GOLD)
	UI.label(overlay,"Ember faded" if dead else "At rest",422,166,665,99,76,UI.IVORY,true)
	if dead:
		UI.label(overlay,"Your weapon mastery endures.",428,278,535,38,22)
		UI.button(overlay,"Wake at the Hearthfire",Rect2(427,353,421,54),return_home).grab_focus()
	else:
		UI.button(overlay,"Resume",Rect2(427,301,421,52),close_overlay).grab_focus()
		UI.button(overlay,"Controls",Rect2(427,364,421,52),open_help)
		UI.button(overlay,"Return to the Hearthfire",Rect2(427,427,421,52),return_home)
	UI.button(overlay,"Title screen",Rect2(427,503,421,52),go_title)

func open_help() -> void:
	overlay.hide()
	help = UI.controls(self,close_help)

func close_help() -> void:
	help.queue_free()
	help = null
	overlay.show()
	(overlay.get_child(4) as Button).grab_focus()

func close_overlay() -> void:
	overlay.queue_free()
	overlay = null
	overlay_mode = ""
	world.process_mode = Node.PROCESS_MODE_INHERIT

func return_home() -> void:
	for foe in foes:
		foe.reset()
	duel = -1
	hero.reset_at(171)
	camera_x = 0
	close_overlay()
	hud.message("Returned to the Hearthfire")

func go_title() -> void:
	get_tree().change_scene_to_file("res://scenes/vale/title.tscn")
