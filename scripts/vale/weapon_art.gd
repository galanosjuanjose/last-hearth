extends Node2D

var slot := 0
var phase := -1.0
var special := false
var guarded := false

func _draw() -> void:
	var grip := Vector2(5, -21)
	if guarded:
		draw_arc(grip, 20, -1.4, 1.3, 9, Color("#a5e8ff"), 2)
	var phase_angle := -0.90
	if phase >= 0:
		phase_angle = lerpf(-2.2, 0.9, smoothstep(0.08, 0.7, phase))
	match slot:
		0:
			var angle_a := phase_angle
			var angle_b := -1.55
			if phase >= 0:
				angle_b = lerpf(-1.9, 1.0, smoothstep(0.44, 0.92, phase))
			blade(grip, angle_a, 24, Color("#d5d8ee"))
			blade(grip + Vector2(-9, 3), angle_b, 19, Color("#989bbf"))
		1:
			var extend := 0.0 if phase < 0 else sin(PI * phase) * (21 if special else 13)
			var axis := Vector2.from_angle(-0.35 if phase < 0 else -0.05)
			var tip := grip + axis * (38 + extend)
			draw_line(grip - axis * 20, tip, Color("#946747"), 3)
			head(tip, axis, 12, 3, Color("#dae4ff"))
		2:
			var axis := Vector2.from_angle(phase_angle)
			var tip := grip + axis * 28
			draw_line(grip - axis * 5, tip, Color("#aa7546"), 4)
			var side := axis.orthogonal()
			draw_colored_polygon(PackedVector2Array([tip-axis*5-side*10,tip+axis*5-side*11,tip+axis*6+side*9,tip-axis*5+side*11]), Color("#8f8fa6"))
			draw_line(tip+axis*5-side*10,tip+axis*6+side*9,Color("#d6c8b1"),2)
	if phase > 0.26 and phase < 0.73 and slot != 1:
		draw_arc(grip, 36 if slot == 0 else 41, phase_angle - 0.95, phase_angle, 9, Color(0.96,0.83,0.57,0.65), 2)

func head(base: Vector2, axis: Vector2, length_px: int, width_px: int, tint: Color) -> void:
	var side := axis.orthogonal() * width_px
	draw_colored_polygon(PackedVector2Array([base-side,base+axis*length_px,base+side]),tint)

func blade(grip: Vector2, angle: float, length_px: int, tint: Color) -> void:
	var axis := Vector2.from_angle(angle)
	draw_line(grip-axis*4,grip+axis*4,Color("#a97e47"),3)
	head(grip+axis*4,axis,length_px,2,tint)
