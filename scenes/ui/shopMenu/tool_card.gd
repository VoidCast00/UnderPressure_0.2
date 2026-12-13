class_name ToolCardUI
extends PanelContainer

#one tool in the Items & Tools page: icon, name, buy button

var id: String  #key in Upgrades.TOOLS

@onready var icon: TextureRect = $VBox/Icon
@onready var name_label: Label = $VBox/Name
@onready var buy_button: Button = $VBox/Buy


func _ready() -> void:
	var tool := Upgrades.tool_data(id)
	icon.texture = tool.icon
	name_label.text = tool.toolName

	buy_button.pressed.connect(_on_buy)
	Upgrades.bought.connect(_on_bought)
	Inventory.cashChanged.connect(refresh)
	refresh()


func _on_buy() -> void:
	Upgrades.buy_tool(id)


func _on_bought(_id: String) -> void:
	refresh()


func refresh() -> void:
	if Upgrades.owns_tool(id):
		buy_button.text = "Owned"
		buy_button.disabled = true
	else:
		buy_button.text = "Buy %d$" % Upgrades.TOOLS[id]["cost"]
		buy_button.disabled = not Upgrades.can_buy_tool(id)
