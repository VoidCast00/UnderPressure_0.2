class_name PickUpSlot
extends PanelContainer

@export var textureRect: TextureRect
@export var amount: Label
@export var nameLabel: Label


var Amount:float;
var texture:Texture2D;
var oreType: String;
var timer: float = 0

func _ready() -> void:
	textureRect.texture = texture
	amount.text = str(Amount) + "x"
	nameLabel.text = str(oreType)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	amount.text = str(Amount) + "x"
	timer -= delta
	modulate.a = timer / 2.0
	if timer <= 0:
		timer = 0
		self.queue_free()
		
