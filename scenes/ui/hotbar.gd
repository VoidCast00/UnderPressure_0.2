extends Control

@export var tools: Array[ToolsData]
@export var container: HBoxContainer
var slotTscn:PackedScene = load("res://slot.tscn")
var slotCount = 4
var nodeSlots: Array[TextureButton] 
var currentSlot = 0
var currentSlotName

func _ready() -> void:
	for i in range(slotCount):
		var slot = slotTscn.instantiate()
		slot.id = i + 1
		var tool :ToolsData = tools.get(i)
		if tool != null:
			print(tools.get(i).icon)
			slot.texture = tools.get(i).icon
		container.add_child(slot)
		nodeSlots.append(slot)
	
	print(nodeSlots)
	highlightSlot()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("inventory1"):
		currentSlot = 0
	if Input.is_action_just_pressed("inventory2"):
		currentSlot = 1
	if Input.is_action_just_pressed("inventory3"):
		currentSlot = 2
	highlightSlot()
		
		

	
func highlightSlot():
	for i in range(slotCount):
		nodeSlots[i].modulate = Color(0.2,0.2,0.2)
	nodeSlots[currentSlot].modulate = Color(1.5,1.5,1.5)
