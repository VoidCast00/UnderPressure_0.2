extends Control

#pay the quota with cash (the paying itself is in Global.pay_quota)

@export var label: Label  #big "x$ left" text
@export var quota_payed: AudioStreamPlayer
@onready var max_button: AnimatedButton = $Frame/VBox/HBoxContainer/Max
@onready var pay_100: AnimatedButton = $"Frame/VBox/HBoxContainer/100"
@onready var pay_50: AnimatedButton = $"Frame/VBox/HBoxContainer/50"
@onready var cash: Label = %Cash
@onready var bar: ProgressBar = %Bar
@onready var paid: Label = %Paid
@onready var days: Label = %Days


func _ready() -> void:
	max_button.pressed.connect(func(): Global.pay_quota(Inventory.cash))
	pay_100.pressed.connect(_pay_fixed.bind(100))
	pay_50.pressed.connect(_pay_fixed.bind(50))


func _process(_delta: float) -> void:
	var left := Global.quota_left()
	label.text = "paid (not for long)" if left <= 0 else "%d$ left" % left
	cash.text = "%d$" % Inventory.cash

	bar.max_value = Global.quota
	bar.value = Global.quotaCompletedAmount
	paid.text = "paid %d / %d$" % [Global.quotaCompletedAmount, Global.quota]

	var days_left := Global.deadline - Global.day
	if days_left <= 0:
		days.text = "last day"
	elif days_left == 1:
		days.text = "1 day left"
	else:
		days.text = "%d days left" % days_left

	pay_50.disabled = left <= 0 or Inventory.cash < 50
	pay_100.disabled = left <= 0 or Inventory.cash < 100
	max_button.disabled = left <= 0 or Inventory.cash <= 0

	if Global.canPlayQoutaSound == true:
		quota_payed.play()
		Global.canPlayQoutaSound = false


#fixed buttons only work if you actually have that much cash
func _pay_fixed(amount: int) -> void:
	if Inventory.cash >= amount:
		Global.pay_quota(amount)
