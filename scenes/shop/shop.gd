extends Node2D

var playerInside:bool = false
@onready var shop_ui: Control = Global.shop_ui
@export var press_e: Label
@onready var sell_arrow: Node2D = $SellArrow  #only after the first dive, until the shop is opened


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#first time back up with something to sell -> point at the shop
	sell_arrow.visible = Global.showSellHint and Inventory.used_space() > 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if shop_ui.visible == true  and Input.is_action_just_pressed("action"):
		shop_ui.visible = false
	else:
		if Input.is_action_just_pressed("action") and playerInside:
			shop_ui.visible = true

	#found the shop, the arrow is done
	if sell_arrow.visible and shop_ui.visible:
		Global.showSellHint = false
		sell_arrow.hide()




func _on_enter_box_body_entered(body: CharacterBody2D) -> void:
	playerInside = true
	press_e.show()
func _on_enter_box_body_exited(body: CharacterBody2D) -> void:
	playerInside = false
	press_e.hide()
	shop_ui.visible = false


func _on_easter_egg_pressed() -> void:
	shop_ui.spawnMoneyParticle(1000)

	Inventory.cash += 1000
