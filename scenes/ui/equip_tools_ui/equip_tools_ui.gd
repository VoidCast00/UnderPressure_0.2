extends VBoxContainer

#hotbar management in the shop: click an owned tool to put it in the hotbar,
#click a hotbar slot to empty it

var slotTscn: PackedScene = load("res://slot.tscn")
@export var container: HBoxContainer
@export var owned_tools: HBoxContainer


func _ready() -> void:
	Inventory.toolsChanged.connect(refresh)
	refresh()


func refresh() -> void:
	for child in container.get_children():
		child.queue_free()
	for child in owned_tools.get_children():
		child.queue_free()

	for i in range(Inventory.slotCount):
		var slot: TextureButton = slotTscn.instantiate()
		slot.id = i + 1
		var tool: ToolsData = Inventory.tools[i] if i < Inventory.tools.size() else null
		if tool != null:
			slot.texture = tool.icon
			slot.tooltip_text = tool.toolName
		slot.pressed.connect(Inventory.unequip_slot.bind(i))
		container.add_child(slot)

	for tool: ToolsData in Inventory.ownedTools:
		var box := VBoxContainer.new()
		var slot: TextureButton = slotTscn.instantiate()
		slot.idVisible = false
		slot.texture = tool.icon
		slot.tooltip_text = tool.toolName
		#already in the hotbar -> dimmed
		if tool in Inventory.tools:
			slot.modulate = Color(1, 1, 1, 0.35)
		slot.pressed.connect(Inventory.equip_tool.bind(tool))
		box.add_child(slot)

		var label := Label.new()
		label.text = tool.toolName
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(label)
		owned_tools.add_child(box)
