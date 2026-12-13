class_name ItemsDetailed
extends MarginContainer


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
	$VBoxContainer/ItemName.text = itemName.capitalize()
	$VBoxContainer/Texture.texture = Ores.icon(itemName)
	$VBoxContainer/SellAmount.text = "x%s, %d$ each" % [String.num(itemCount, 2).trim_suffix(".0"), sellAmount]
	$VBoxContainer/Total.text = "%d$" % roundi(itemCount * sellAmount)
	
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
	parent.itemSold.call_deferred()
