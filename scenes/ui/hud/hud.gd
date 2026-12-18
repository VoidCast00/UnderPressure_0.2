extends CanvasLayer

#everything the player sees while playing: oxygen, depth, inventory (hold the inventory key)
#+ first-dive hints in the Hint label under the depth meter:
#   "Press Tab to see your inventory" after the first pickup (once the laser tutorial is done), until Tab is pressed
#   "Low O2! Follow the compass to the anchor" when 20 s of oxygen are left

const LOW_O2_HINT := 20.0  #seconds of oxygen left

@onready var inventory_ui: PanelContainer = $InventoryUI
@onready var oxygen_gauge: OxygenGauge = $OxygenGauge
@onready var low_o2_blur: ColorRect = $LowO2Blur
@onready var label: Label = $Panel/Label
@onready var hint: Label = $Hint

var inventory_hint_waiting := false  #picked something up, didn't open the inventory yet


func _ready() -> void:
	hint.hide()
	Inventory.changed.connect(_on_inventory_changed)


func _process(_delta: float) -> void:
	#hold the inventory key to see what you carry
	inventory_ui.visible = Input.is_action_pressed("inventory")
	label.visible = oxygen_gauge.visible

	#blur kicks in below 25% oxygen and is full strength when empty
	var ratio := Inventory.oxygen / Inventory.oxygenTankSize
	var pulse := 0.8 + 0.2 * sin(Time.get_ticks_msec() / 300.0)
	low_o2_blur.material.set_shader_parameter("strength", clampf(1.0 - ratio / 0.25, 0.0, 1.0) * pulse)

	_update_hint()


#=== first-dive hints ==========================================================

func _on_inventory_changed(_item: String, amount: float) -> void:
	if amount > 0.0 and Global.firstDive and not Global.inventoryHintDone:
		inventory_hint_waiting = true


func _update_hint() -> void:
	#opened the inventory -> that hint is done
	if inventory_hint_waiting and inventory_ui.visible:
		inventory_hint_waiting = false
		Global.inventoryHintDone = true

	var text := ""
	if Global.firstDive and oxygen_gauge.visible:  #gauge is only shown underwater
		if Inventory.oxygen > 0.0 and Inventory.oxygen <= LOW_O2_HINT:
			text = "Low O2! Follow the compass to the anchor"
		elif inventory_hint_waiting and Global.laserTutorialDone:  #don't talk over the "hold LMB" ring
			text = "Press " + _key_name("inventory") + " to see your inventory"

	hint.visible = text != ""
	hint.text = text
	hint.modulate.a = 0.75 + 0.25 * sin(Time.get_ticks_msec() / 200.0)  #slow blink


#key bound to an action, as text ("Tab")
func _key_name(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var code: Key = event.keycode if event.keycode != KEY_NONE else event.physical_keycode
			return OS.get_keycode_string(code)
	return "Tab"
