extends CanvasLayer

#everything the player sees while playing: oxygen, cash, inventory (hold the inventory key)

@onready var inventory_ui: PanelContainer = $InventoryUI
@onready var oxygen_gauge: OxygenGauge = $OxygenGauge
@onready var cash: Label = $Cash
@onready var low_o2_blur: ColorRect = $LowO2Blur
@onready var label: Label = $Panel/Label


func _process(_delta: float) -> void:
	cash.text = "cash: %d" % Inventory.cash

	#holding the key swaps the cash label for the full inventory
	var open := Input.is_action_pressed("inventory")
	inventory_ui.visible = open
	cash.visible = not open and not oxygen_gauge.visible #O2 tank only shows while diving -> no cash in the water
	label.visible = oxygen_gauge.visible

	#blur kicks in below 25% oxygen and is full strength when empty
	var ratio := Inventory.oxygen / Inventory.oxygenTankSize
	var pulse := 0.8 + 0.2 * sin(Time.get_ticks_msec() / 300.0)
	low_o2_blur.material.set_shader_parameter("strength", clampf(1.0 - ratio / 0.25, 0.0, 1.0) * pulse)
