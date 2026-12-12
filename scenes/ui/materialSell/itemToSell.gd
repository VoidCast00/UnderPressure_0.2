class_name ItemObjUI
extends PanelContainer

var itemName:String;
var itemCount:float
var sellAmount:float;
var parent: Node

@onready var sellButton: AnimatedButton = $HBox/Sell
@export var item_sell_info: PackedScene

func _ready() -> void:
	sellButton.pressed.connect(showDetail)
	$HBox/ItemName.text = str(itemName)
	$HBox/Count.text = "%.2f" % itemCount + "g  X " + "%.0f" % sellAmount

	
func showDetail():
	self.parent.showItemDetailed(self)
