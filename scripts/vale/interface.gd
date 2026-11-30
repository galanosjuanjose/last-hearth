extends RefCounted

const GOLD := Color("#dfbb80")
const IVORY := Color("#f6eada")
const MUTED := Color("#c0b8c9")
const DARK := Color("#101021ed")
static var display_font: SystemFont
static var text_font: SystemFont

static func font(serif: bool) -> Font:
	if not display_font:
		display_font = SystemFont.new()
		display_font.font_names = PackedStringArray(["Georgia", "Noto Serif", "serif"])
		text_font = SystemFont.new()
		text_font.font_names = PackedStringArray(["Segoe UI", "Noto Sans", "sans-serif"])
	return display_font if serif else text_font

static func label(parent: Node, words: String, x: float, y: float, width: float, height: float, points: int, tint: Color = IVORY, serif := false) -> Label:
	var item := Label.new()
	item.position = Vector2(x,y)
	item.size = Vector2(width,height)
	item.text = words
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_override("font", font(serif))
	item.add_theme_font_size_override("font_size", points)
	item.add_theme_color_override("font_color", tint)
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	return item

static func rect(parent: Node, bounds: Rect2, tint: Color) -> ColorRect:
	var item := ColorRect.new()
	item.position = bounds.position
	item.size = bounds.size
	item.color = tint
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	return item

static func style(fill: Color, edge: Color, left: int = 1) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_border_width_all(1)
	box.border_width_left = left
	box.border_color = edge
	box.content_margin_left = 20
	box.content_margin_right = 20
	return box

static func button(parent: Node, words: String, bounds: Rect2, callback: Callable) -> Button:
	var item := Button.new()
	item.text = words
	item.position = bounds.position
	item.size = bounds.size
	item.alignment = HORIZONTAL_ALIGNMENT_LEFT
	item.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	item.add_theme_font_override("font", font(true))
	item.add_theme_font_size_override("font_size", 23)
	item.add_theme_color_override("font_color", IVORY)
	item.add_theme_stylebox_override("normal",style(Color("#161528cd"),Color("#635665")))
	item.add_theme_stylebox_override("hover",style(Color("#37303a"),GOLD,3))
	item.add_theme_stylebox_override("pressed",style(Color("#4c3b39"),GOLD,3))
	var focus := style(Color.TRANSPARENT,GOLD,3)
	focus.draw_center = false
	item.add_theme_stylebox_override("focus",focus)
	parent.add_child(item)
	item.pressed.connect(callback)
	return item

static func controls(parent: Node, back: Callable) -> Control:
	var pane := Control.new()
	parent.add_child(pane)
	pane.size = Vector2(1280,720)
	rect(pane,Rect2(0,0,1280,720),Color("#090917e8"))
	label(pane,"Field controls",204,65,850,74,58,IVORY,true)
	var entries := [
		["A / D  or  ← / →","Move"], ["W  or  ↑","Jump"], ["Space","Roll through a strike"],
		["J  or  left mouse","Attack"], ["K  or  right mouse","Parry a strike while facing it"],
		["L","Use the equipped weapon’s rank II technique"], ["E","Rest, start a trial, or repeat a duel"],
		["1 / 2 / 3","Equip a weapon at the rack"], ["Esc","Pause or return"]
	]
	for i in entries.size():
		var y := 158 + i*43
		rect(pane,Rect2(206,y+37,856,1),Color("#3e394d"))
		label(pane,entries[i][0],208,y,245,32,18,GOLD)
		label(pane,entries[i][1],486,y,590,32,20)
	var done := button(pane,"Back",Rect2(206,584,210,48),back)
	done.grab_focus()
	return pane
