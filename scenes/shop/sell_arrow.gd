extends Node2D

#first time back up from a dive: bouncing arrow + "Sell" above the shop (made by shop.gd)
#while the shop is off screen the arrow waits at the screen edge and points towards it

const MARGIN := 160.0  #world px from the screen edge while it waits there
const BOB := 20.0
const COLOR := Color(1, 0.86, 0.25)
const OUTLINE := Color(0.02, 0.05, 0.1)
#arrow pointing down, tip at (0, 0)
const SHAPE: PackedVector2Array = [
	Vector2(0, 0), Vector2(45, -50), Vector2(16, -50), Vector2(16, -115),
	Vector2(-16, -115), Vector2(-16, -50), Vector2(-45, -50),
]

var target := Vector2.ZERO  #global point just above the shop
var pointing := Vector2.DOWN
var time := 0.0
var label := Label.new()


func _ready() -> void:
	z_index = 20
	label.text = "Sell"
	label.add_theme_font_size_override("font_size", 48)
	label.add_theme_color_override("font_color", COLOR)
	label.add_theme_color_override("font_outline_color", OUTLINE)
	label.add_theme_constant_override("outline_size", 14)
	add_child(label)


func _process(delta: float) -> void:
	time += delta

	#what the camera sees, in world coordinates
	var view := get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	var inner := view.grow(-MARGIN)

	var pos := target
	pointing = Vector2.DOWN
	if not inner.has_point(target):
		pos = target.clamp(inner.position, inner.end)
		pointing = (target - pos).normalized()

	global_position = pos - pointing * BOB * (0.5 + 0.5 * sin(time * 5.0))
	label.position = -pointing * 175.0 - label.size / 2.0  #behind the tail
	queue_redraw()


func _draw() -> void:
	var points := PackedVector2Array()
	for p in SHAPE:
		points.append(p.rotated(pointing.angle() - PI / 2.0))
	draw_colored_polygon(points, COLOR)
	points.append(points[0])
	draw_polyline(points, OUTLINE, 8.0)
