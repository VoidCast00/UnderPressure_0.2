extends TextureButton

@export var label: Label
@export var texture_rect: TextureRect

var id:int	
var idVisible = true
var texture:Texture2D
func _ready() -> void:
	updateStats()
	
	
func updateStats():
	label.visible = idVisible
	label.text = str(id)
	texture_rect.texture = texture
