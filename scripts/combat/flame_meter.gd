class_name FlameMeter
extends HBoxContainer
## Shows the flame as a row of small squares.
## Lit squares are orange, empty ones are dark.

const LIT_COLOR := Color(1.0, 0.6, 0.15)
const UNLIT_COLOR := Color(0.22, 0.2, 0.22)


func set_flame(value: int) -> void:
	# Each child of this node is one square. Light up the first "value" of them.
	var squares := get_children()
	for i in squares.size():
		squares[i].color = LIT_COLOR if i < value else UNLIT_COLOR
