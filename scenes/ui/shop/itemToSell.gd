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
	$HBox/Icon.texture = Ores.icon(itemName)
	$HBox/ItemName.text = itemName.capitalize()
	$HBox/Count.text = "x" + String.num(itemCount, 2).trim_suffix(".0")
	$HBox/Value.text = "%d$" % roundi(itemCount * sellAmount)

	
func showDetail():
	self.parent.showItemDetailed(self)
