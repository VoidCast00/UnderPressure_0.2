extends TextureButton

@export var label: Label

var labelNum = 0

func _process(delta: float) -> void:
	label.text = str(labelNum)
	
	
