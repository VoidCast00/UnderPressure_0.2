class_name BuyingObjUI
extends PanelContainer

@export var name1: Label
@export var desc: Label

var id:String;  #key in Upgrades.Items
var itemName:String;
var description:String;
var sellAmount:float;
@export var sellButton: AnimatedButton

func _ready() -> void:
	sellButton.pressed.connect(pay)
	Upgrades.bought.connect(_on_bought)
	Inventory.cashChanged.connect(refresh)
	name1.text = str(itemName)
	desc.text = str(description)
	refresh()

func pay():
	Upgrades.buy_item(id)

func _on_bought(_id: String) -> void:
	refresh()

#one time items (flashlight) say "Owned" after buying, the rest can be bought again
func refresh() -> void:
	if Upgrades.owns_item(id):
		sellButton.text = "Owned"
		sellButton.disabled = true
	else:
		sellButton.text = "Buy " + str(int(sellAmount)) + "$"
		sellButton.disabled = not Upgrades.can_buy_item(id)
