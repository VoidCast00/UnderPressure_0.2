extends Node2D

#first time back up from a dive: bouncing arrow + "Sell" over the shop (shop.gd shows / hides it)
#put the SellArrow node where the arrow should point, the tip of the arrow is at its position
#while that spot is off screen the arrow waits at the screen edge and points towards it

const MARGIN := 160.0  #world px from the screen edge while it waits there
const BOB := 20.0      #how far it bounces
const LABEL_DISTANCE := 175.0  #"Sell" sits this far behind the tip

@onready var pivot: Node2D = $Pivot  #arrow shape, points down
@onready var label: Label = $Label

var target := Vector2.ZERO
var time := 0.0


func _ready() -> void:
	target = global_position


func _process(delta: float) -> void:
	if not visible:
		return
	time += delta

	#what the camera sees, in world coordinates
	var view := get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	var inner := view.grow(-MARGIN)

	#on screen: point down at the shop, off screen: wait at the edge and point at it
	var pos := target
	var pointing := Vector2.DOWN
	if not inner.has_point(target):
		pos = target.clamp(inner.position, inner.end)
		pointing = (target - pos).normalized()

	global_position = pos - pointing * BOB * (0.5 + 0.5 * sin(time * 5.0))
	pivot.rotation = pointing.angle() - PI / 2.0
	label.position = -pointing * LABEL_DISTANCE - label.size / 2.0
