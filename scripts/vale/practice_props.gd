extends Node2D

const PROPS := preload("res://assets/vale/terrace_props.png")

var clock := 0.0
var recoil := 0.0

func _process(dt: float) -> void:
	clock += dt
	recoil = maxf(0,recoil-dt)
	queue_redraw()

func _draw() -> void:
	var fire := Vector2(115, 234)
	for i in range(6,0,-1):
		draw_circle(fire, i*6, Color(1,0.55,0.15,0.017))
	var flicker := sin(clock*9.0)*2
	flame(fire,10, flicker, Color("#e57234"))
	flame(fire+Vector2(1,1),6,-flicker,Color("#ffcb6a"))
	flame(fire,3,0,Color("#fff2bc"))
	draw_texture_rect_region(PROPS,Rect2(95,233,40,32),Rect2(705,207,481,380))
	for i in 9:
		var age := fmod(clock*0.44+i*0.13,1.0)
		var p := fire+Vector2(sin(i*13.0+age*5)*9+age*7,-age*40)
		draw_rect(Rect2(p,Vector2(1,2)),Color(1,0.71,0.31,1.0-age))
	var sway := sin(recoil*33)*recoil*12
	draw_set_transform(Vector2(735,265),sway*0.046,Vector2.ONE)
	draw_texture_rect_region(PROPS,Rect2(-18,-54,36,54),Rect2(757,643,363,573),Color("#d6c5ce"))

func flame(at: Vector2, radius: float, bend: float, tint: Color) -> void:
	var outline := PackedVector2Array([Vector2(-1,0),Vector2(-0.9,-0.9),Vector2(-0.4,-0.65),Vector2(0,-2.6),Vector2(0.45,-1.45),Vector2(0.75,-1.7),Vector2(1,-0.4),Vector2(0.65,0.1)])
	for i in outline.size():
		outline[i] = (at + outline[i]*radius + Vector2(bend*absf(outline[i].y),0)).round()
	draw_colored_polygon(outline,tint)
