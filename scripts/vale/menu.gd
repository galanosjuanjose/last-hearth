extends Control

const UI := preload("res://scripts/vale/interface.gd")
const TITLE := preload("res://assets/vale/hearth_title.png")
var choices := Control.new()
var help: Control
var first: Button
var clock := 0.0
var sparks := Node2D.new()

func _ready() -> void:
	var art := TextureRect.new()
	art.texture = TITLE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.size = Vector2(1280,720)
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	add_child(sparks)
	sparks.draw.connect(draw_sparks)
	add_child(choices)
	choices.size = Vector2(1280,720)
	UI.rect(choices,Rect2(92,132,39,2),UI.GOLD)
	UI.label(choices,"A S H E N   V A L E",145,117,310,30,15,UI.GOLD)
	UI.label(choices,"The Last",86,154,545,95,78,UI.IVORY,true)
	UI.label(choices,"Hearth",81,225,555,137,118,UI.IVORY,true)
	UI.label(choices,"Training grounds",94,356,460,32,23,UI.MUTED,true)
	first = UI.button(choices,"Enter the vale",Rect2(94,428,285,54),enter_vale)
	UI.button(choices,"Controls",Rect2(94,493,285,49),show_controls)
	UI.button(choices,"Quit game",Rect2(94,552,285,49),get_tree().quit)
	first.grab_focus()

func _process(dt: float) -> void:
	clock += dt
	sparks.queue_redraw()

func draw_sparks() -> void:
	for i in 20:
		var age := fmod(clock*0.16+i*0.113,1)
		var x := 981 + sin(i*5+age*6)*12 + age*30
		var y := 455 - age*106
		sparks.draw_rect(Rect2(x,y,2,2),Color(1,0.71,0.37,sin(age*PI)*0.8))

func enter_vale() -> void:
	get_tree().change_scene_to_file("res://scenes/vale/training_grounds.tscn")

func show_controls() -> void:
	choices.hide()
	help = UI.controls(self,close_controls)

func close_controls() -> void:
	help.queue_free()
	help = null
	choices.show()
	first.grab_focus()

func _unhandled_key_input(event: InputEvent) -> void:
	if help and event.is_action_pressed("ui_cancel"):
		close_controls()
