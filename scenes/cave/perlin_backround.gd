extends ColorRect

@export var _static:bool = false
@onready var camera: Node = get_parent()
func _ready() -> void:
	top_level = true



func _process(_delta: float) -> void:
	if _static:
		pass

	else:
		#cover the screen
		if camera is Camera2D:
			var _camera:= camera as Camera2D
			var screen := get_viewport_rect().size / _camera.zoom
			size = screen
			global_position = _camera.get_screen_center_position() - screen / 2

			#parallax
			material.set_shader_parameter("camera_pos", _camera.get_screen_center_position())
