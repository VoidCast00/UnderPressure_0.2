class_name ItemsDetailed
extends PanelContainer


var itemName:String;
var sellAmount:float;
var itemTexture: TextureRect;
var itemCount: float
var parent: Node
var grandparent: Node

@export var sellButton: AnimatedButton


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sellButton.pressed.connect(sell)
	$VBoxContainer/ItemName.text = itemName
	$VBoxContainer/Texture.texture = Global.ITEM_ICONS.get(itemName)
	$VBoxContainer/SellAmount.text = str(sellAmount) + " X " + str(itemCount)
	
func sell() -> void:
	Inventory.cash += roundi(itemCount * sellAmount)
	Inventory.remove(itemName,itemCount)
	parent.spawnMoneyParticle(itemCount * sellAmount)
	
	var p := AudioStreamPlayer.new()
	p.stream = $SellSound.stream
	get_tree().current_scene.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	grandparent.queue_free()
	self.queue_free()
