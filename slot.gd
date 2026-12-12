extends TextureButton

@export var label: Label
@export var texture_rect: TextureRect

var id:int	
var texture:Texture2D
func _ready() -> void:
	label.text = str(id)
	texture_rect.texture = texture
	
	
	
