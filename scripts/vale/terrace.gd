extends Node2D

const Hero := preload("res://scripts/vale/wanderer.gd")
const TILE := preload("res://assets/Gothic-Castle-Files/PNG/layers/gothic-castle-tileset.png")
const PROPS := preload("res://assets/vale/terrace_props.png")
const FLOOR := 265
const STONES := ["#29283d","#302e45","#252538","#343247","#2a293b"]
var rng := RandomNumberGenerator.new()

func _draw() -> void:
	rng.seed = 9384
	# Whole arches and surviving columns distinguish the four practice areas.
	for x in [34, 920, 1850]:
		draw_texture_rect_region(PROPS, Rect2(x,115,139,150), Rect2(53,12,546,591), Color("#a09ab9"))
	for x in [391, 549, 839, 1331, 1488, 2045]:
		draw_texture_rect_region(PROPS, Rect2(x,192,28,73), Rect2(71,211,147,389), Color("#9891ac"))
	for x in range(0, 2112, 37):
		var h := rng.randi_range(7, 19)
		box(x, FLOOR-h, 36, h, "#353346")
		box(x, FLOOR-h, 36, 2, "#625c70")
	box(0,FLOOR,2112,110,"#181823")
	for row in 8:
		for col in range(-1, 54):
			var x := col * 41 + row % 2 * 18
			var y := FLOOR + 8 + row * 12
			box(x+1,y,39,10,STONES[rng.randi_range(0,4)])
			box(x+3,y,33,1,"#464051")
			box(x+32,y+8,6,1,"#201f30")
	for x in range(0,2112,32):
		draw_texture_rect_region(TILE, Rect2(x,FLOOR,32,10), Rect2(32,32,32,10), Color("#b5a8bc"))
	for i in 250:
		var x := rng.randi_range(0,2110)
		var h := rng.randi_range(2,8)
		draw_line(Vector2(x,FLOOR),Vector2(x-2,FLOOR-h),Color("#53604f"),1)
	for step: Rect2 in Hero.STEPS:
		box(step.position.x,step.position.y,step.size.x,step.size.y,"#302f43")
		for x in range(int(step.position.x), int(step.end.x), 16):
			draw_texture_rect_region(TILE,Rect2(x,step.position.y,mini(16,int(step.end.x)-x),10),Rect2(32,32,16,10),Color("#b5a8bc"))
	draw_texture_rect_region(PROPS,Rect2(558,196,70,69),Rect2(41,645,561,572),Color("#d0bfd0"))
	for x in [945, 1488]:
		box(x-5,231,10,34,"#383345")
		box(x-8,254,16,11,"#656070")
		draw_colored_polygon(PackedVector2Array([Vector2(x,220),Vector2(x+6,230),Vector2(x,239),Vector2(x-6,230)]),Color("#b29b79"))

func box(x: float, y: float, w: float, h: float, color: String) -> void:
	draw_rect(Rect2(x,y,w,h),Color(color))
