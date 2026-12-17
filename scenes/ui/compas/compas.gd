extends Control

#needle points from the player to the anchor (the red end points at the anchor)

@export var face: TextureRect
@export var needle: TextureRect


func _process(_delta: float) -> void:
	var player := Global.player
	var anchor := Global.anchor
	#only in the water: player and anchor only exist in the cave
	#(hides the children, so the Compas node itself stays free for the buy logic)
	var in_water := is_instance_valid(player) and is_instance_valid(anchor)
	needle.visible = in_water
	face.visible = in_water
	if not in_water:
		return
	#screen positions, so it stays right even if the camera moves or rotates
	var from := player.get_global_transform_with_canvas().origin
	var to := anchor.get_global_transform_with_canvas().origin
	#spin around the middle (not the top-left corner), the needle art points up -> +90°
	needle.pivot_offset = needle.size / 2.0
	needle.rotation = from.angle_to_point(to) + PI / 2.0
