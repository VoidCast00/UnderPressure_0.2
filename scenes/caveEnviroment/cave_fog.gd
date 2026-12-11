extends ColorRect

#fog over the cave, follows the camera like PerlinBackround
#(density + color are set by DepthAtmosphere based on depth)

@onready var camera: Camera2D = get_parent()


func _ready() -> void:
	top_level = true                             #ignore the camera's transform, we place it ourselves
	mouse_filter = Control.MOUSE_FILTER_IGNORE   #don't block mouse clicks (mining!)


func _process(_delta: float) -> void:
	#cover the screen
	var screen := get_viewport_rect().size / camera.zoom
	size = screen
	global_position = camera.get_screen_center_position() - screen / 2

	#parallax + world position
	material.set_shader_parameter("camera_pos", camera.get_screen_center_position())
