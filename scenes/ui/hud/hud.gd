extends CanvasLayer

#everything the player sees while playing: oxygen, depth, inventory (hold the inventory key)
#+ first-dive hints under the depth label:
#   "Press Tab to see your inventory" after the first pickup (once the laser tutorial is done), until Tab is pressed
#   "Low O2! Follow the compass to the anchor" when 20 s of oxygen are left

const LOW_O2_HINT := 20.0  #seconds of oxygen left

@onready var inventory_ui: PanelContainer = $InventoryUI
@onready var oxygen_gauge: OxygenGauge = $OxygenGauge
@onready var low_o2_blur: ColorRect = $LowO2Blur
@onready var label: Label = $Panel/Label

var hint := Label.new()
var inventory_hint_waiting := false  #picked something up, didn't open the inventory yet


func _ready() -> void:
	#same look as the depth label, just below it
	hint.set_anchors_preset(Control.PRESET_CENTER_TOP)
	hint.offset_left = -400
	hint.offset_right = 400
	hint.offset_top = 140
	hint.offset_bottom = 180
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 30)
	hint.add_theme_color_override("font_color", Color(1, 0.86, 0.25))
	hint.add_theme_color_override("font_outline_color", Color(0.02, 0.05, 0.1))
	hint.add_theme_constant_override("outline_size", 8)
	hint.hide()
	add_child(hint)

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
	if inventory_hint_waiting and inventory_ui.visible:
		inventory_hint_waiting = false
		Global.inventoryHintDone = true

	var text := ""
	if Global.firstDive and oxygen_gauge.visible:  #gauge is only shown underwater
		if Inventory.oxygen > 0.0 and Inventory.oxygen <= LOW_O2_HINT:
			text = "Low O2! Follow the compass to the anchor"
		elif inventory_hint_waiting and Global.laserTutorialDone:  #don't talk over the "hold LMB" ring
			text = "Press %s to see your inventory" % _key_name("inventory")

	hint.visible = text != ""
	hint.text = text
	hint.modulate.a = 0.75 + 0.25 * sin(Time.get_ticks_msec() / 200.0)


#key bound to an action, as text ("Tab")
func _key_name(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var code: Key = event.keycode if event.keycode != KEY_NONE else event.physical_keycode
			return OS.get_keycode_string(code)
	return "Tab"
