extends Control

var slotTscn:PackedScene = load("res://slot.tscn")
var slotCount = 3
@export var container: HBoxContainer
@export var owned_tools: HBoxContainer
var selectedOwnedToolNode:TextureButton
var selectedOwnedToolData:ToolsData

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Inventory.tools.resize(Inventory.slotCount)
	updateHotbar()
		
	for tool:ToolsData in Inventory.ownedTools:
		var slot:TextureButton = slotTscn.instantiate()
		slot.idVisible = false
		slot.texture = tool.icon
		owned_tools.add_child(slot)
		slot.button_down.connect(func():
			for i in range(slotCount):
				if Inventory.tools[i] == null and not Inventory.tools.has(tool):
					
					Inventory.tools[i] = tool
					updateHotbar()
					return
			)


func updateHotbar():
	for child in container.get_children():
		child.queue_free()   
	for i in range(slotCount):
		var slot:TextureButton = slotTscn.instantiate()
		slot.id = i + 1
		var tool: ToolsData = Inventory.tools[i] if i < Inventory.tools.size() else null
		if tool != null:
			slot.texture = Inventory.tools.get(i).icon
		container.add_child(slot)
		slot.button_down.connect(func():
			Inventory.tools[Inventory.tools.find(tool)] = null
			updateHotbar()
			)

func highlightOwnedSlot():
	var ownedToolNodes:Array[TextureButton] = []
	ownedToolNodes.assign(owned_tools.get_children().filter(func(x): return x is TextureButton ))
	for tool in ownedToolNodes:
		tool.modulate = Color(1,1,1)
	if selectedOwnedToolNode:
		selectedOwnedToolNode.modulate = Color(1.5,1.5,1.5)
