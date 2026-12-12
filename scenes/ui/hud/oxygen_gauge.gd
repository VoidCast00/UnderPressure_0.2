class_name OxygenGauge
extends TextureProgressBar

#simple pixel O2 tank next to the hotbar (placeholder sprites), look is set up in OxygenGauge.tscn

@onready var label: Label = $Label


func _process(_delta: float) -> void:
	max_value = Inventory.oxygenTankSize
	value = Inventory.oxygen
	label.text = "O2\n%d" % ceili(value)
