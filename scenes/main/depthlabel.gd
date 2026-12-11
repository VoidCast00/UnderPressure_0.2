extends Label


func _process(delta: float) -> void:
	text = "Depth Level: " + str(Global.depthLevel)
