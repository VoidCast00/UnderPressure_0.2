extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$Line2D.global_rotation = Vector2.RIGHT.rotated(Global. angle_to_point(Vector2.ZERO))
