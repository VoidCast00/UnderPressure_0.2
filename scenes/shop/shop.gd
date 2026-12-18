extends Node2D

const SellArrow := preload("res://scenes/shop/sell_arrow.gd")

var playerInside:bool = false
@onready var shop_ui: Control = Global.shop_ui
@export var press_e: Label
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var sell_arrow: Node2D = null  #only after the first dive, until the shop is opened


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#first time back up with something to sell -> point at the shop
	if Global.showSellHint and Inventory.used_space() > 0:
		sell_arrow = SellArrow.new()
		add_child(sell_arrow)
		var tex := sprite.sprite_frames.get_frame_texture(sprite.animation, 0)
		var top := sprite.global_position.y - tex.get_height() * sprite.global_scale.y / 2.0
		sell_arrow.target = Vector2(sprite.global_position.x, top - 30.0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if shop_ui.visible == true  and Input.is_action_just_pressed("action"):
		shop_ui.visible = false
	else:
		if Input.is_action_just_pressed("action") and playerInside:
			shop_ui.visible = true

	#found the shop, the arrow is done
	if sell_arrow and shop_ui.visible:
		Global.showSellHint = false
		sell_arrow.queue_free()
		sell_arrow = null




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
