extends Control

@export var h_box_container: HBoxContainer

var slots: Array = [ToolsData]
var slot = 0

func _ready() -> void:
	slots = h_box_container.get_children()
	labelEverySlot()
	highlightSlot()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("inventory1"):
		slot = 0
	if Input.is_action_just_pressed("inventory2"):
		slot = 1
	if Input.is_action_just_pressed("inventory3"):
		slot = 2
	highlightSlot()
		
		
func labelEverySlot():
	for i in range(3):
		slots[i].labelNum = i + 1
	
func highlightSlot():
	for i in range(3):
		slots[i].modulate = Color(0.2,0.2,0.2)
	slots[slot].modulate = Color(1.5,1.5,1.5)
