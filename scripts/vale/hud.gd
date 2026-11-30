extends Control

const UI := preload("res://scripts/vale/interface.gd")
const Mastery := preload("res://scripts/vale/mastery.gd")
var hp: ColorRect
var breath: ColorRect
var hp_text: Label
var area: Label
var route: Label
var weapon: Label
var xp: Label
var hint: Label
var detail: Label
var toast: Label
var toast_left := 0.0
var enemy_panel := Control.new()
var enemy_fill: ColorRect
var enemy_label: Label

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.rect(self,Rect2(26,22,259,88),UI.DARK)
	UI.rect(self,Rect2(26,22,2,88),UI.GOLD)
	UI.label(self,"T H E   K E P T",43,26,160,25,14,UI.GOLD)
	hp_text = UI.label(self,"",176,26,89,25,15)
	hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI.label(self,"HP",43,54,35,17,12)
	UI.label(self,"STA",43,78,35,17,12)
	UI.rect(self,Rect2(78,60,187,7),Color("#453643"))
	UI.rect(self,Rect2(78,84,187,5),Color("#303b3d"))
	hp = UI.rect(self,Rect2(78,60,187,7),Color("#d28078"))
	breath = UI.rect(self,Rect2(78,84,187,5),Color("#91b899"))
	UI.rect(self,Rect2(897,22,357,88),UI.DARK)
	area = UI.label(self,"",906,27,329,42,30,UI.IVORY,true)
	area.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	route = UI.label(self,"",906,72,329,25,15,UI.GOLD)
	route.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	UI.rect(self,Rect2(0,603,1280,117),Color("#101020f8"))
	UI.rect(self,Rect2(0,603,1280,1),Color("#776472"))
	UI.rect(self,Rect2(890,624,1,75),Color("#4f4354"))
	hint = UI.label(self,"",40,612,837,46,26,UI.IVORY,true)
	detail = UI.label(self,"",41,660,830,41,17,UI.MUTED)
	weapon = UI.label(self,"",919,616,346,42,25,UI.GOLD,true)
	xp = UI.label(self,"",921,659,339,37,16,UI.MUTED)
	toast = UI.label(self,"",192,136,896,49,25,UI.IVORY,true)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.add_theme_constant_override("outline_size",6)
	toast.add_theme_color_override("font_outline_color",Color("#171321"))
	add_child(enemy_panel)
	UI.rect(enemy_panel,Rect2(455,21,370,66),UI.DARK)
	enemy_label = UI.label(enemy_panel,"",465,26,350,31,22,UI.IVORY,true)
	enemy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UI.rect(enemy_panel,Rect2(475,64,330,5),Color("#493b49"))
	enemy_fill = UI.rect(enemy_panel,Rect2(475,64,330,5),Color("#d89c80"))
	enemy_panel.hide()

func update_player(health: int, stamina: float, book: Mastery) -> void:
	hp.size.x = 187*health/100.0
	breath.size.x = 187*stamina/100.0
	hp_text.text = "%d / 100" % health
	var rank := book.rank_for(book.equipped)
	weapon.text = "%s   ·   %s" % [Mastery.NAMES[book.equipped],["I","II","III","IV","V"][rank-1]]
	xp.text = "%s     ·     %s" % [book.progress_text(), "Skill at rank II" if rank < 2 else "L   " + Mastery.TECHNIQUES[book.equipped]]

func update_enemy(foe_name: String, current: int, maximum: int) -> void:
	enemy_panel.visible = current > 0
	enemy_label.text = foe_name
	enemy_fill.size.x = 330.0*current/maximum

func message(words: String) -> void:
	toast.text = words
	toast_left = 2.1
	toast.modulate.a = 1

func tick(dt: float) -> void:
	toast_left = maxf(0,toast_left-dt)
	toast.modulate.a = clampf(toast_left*3,0,1)
