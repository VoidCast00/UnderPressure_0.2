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
		var tool: ToolsData = tools[i] if i < tools.size() else null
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
	equipTool()


#puts the selected slot's tool into Player/Tool (replaces the old one) and sets Inventory.currentTool
func equipTool() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return #no player (shop / menu)
	var data: ToolsData = tools[currentSlot] if currentSlot < tools.size() else null
	if data == null or data.tool == null:
		return #empty slot, keep holding the old tool

	var holder: Node = player.get_node("Tool")
	if holder.get_child_count() > 0 and holder.get_child(0).scene_file_path == data.tool.resource_path:
		return #already holding this tool

	for old in holder.get_children():
		holder.remove_child(old)
		old.queue_free()
	holder.add_child(data.tool.instantiate())
	Inventory.currentTool = data.toolType

	
func highlightSlot():
	for i in range(slotCount):
		nodeSlots[i].modulate = Color(0.2,0.2,0.2)
	nodeSlots[currentSlot].modulate = Color(1.5,1.5,1.5)
