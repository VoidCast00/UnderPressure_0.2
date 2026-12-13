extends Control


@export var container: HBoxContainer
var slotTscn:PackedScene = load("res://slot.tscn")
var nodeSlots: Array[TextureButton] 
var currentSlot = 0
var currentSlotName
var equipped: Node #tool currently in the player's hand
var equippedData: ToolsData

func _ready() -> void:
	
	for i in range(Inventory.slotCount):
		var slot = slotTscn.instantiate()
		slot.id = i + 1
		slot.pressed.connect(func(): currentSlot = i) #click a slot to select it
		container.add_child(slot)
		nodeSlots.append(slot)

	Inventory.toolsChanged.connect(refreshIcons) #bought / moved in the shop
	refreshIcons()
	highlightSlot()


func refreshIcons() -> void:
	for i in range(Inventory.slotCount):
		var tool: ToolsData = Inventory.tools[i] if i < Inventory.tools.size() else null
		nodeSlots[i].texture = tool.icon if tool else null
		nodeSlots[i].updateStats()

#scroll wheel cycles through the slots (wraps around)
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		currentSlot = posmod(currentSlot + 1, Inventory.slotCount)
	elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
		currentSlot = posmod(currentSlot - 1, Inventory.slotCount)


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


#puts the selected slot's tool on its spawnpoint in the player (replaces the old one) and sets Inventory.currentTool
func equipTool() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return #no player (shop / menu)
	var data: ToolsData = Inventory.tools[currentSlot] if currentSlot < Inventory.tools.size() else null
	if data == null or data.tool == null:
		return #empty slot, keep holding the old tool
	if data == equippedData and is_instance_valid(equipped):
		return #already holding this tool

	if is_instance_valid(equipped):
		equipped.queue_free()
	#child of the marker -> turns with the player, so the tool always points forward (player's up)
	var spawn: Node = player.get_node_or_null("SpawnPoints/" + data.spawnPoint) if data.spawnPoint != "" else null
	equipped = data.tool.instantiate()
	(spawn if spawn else player.get_node("Tool")).add_child(equipped)
	equippedData = data
	Inventory.currentTool = data.toolType

	
func highlightSlot():
	for i in range(Inventory.slotCount):
		nodeSlots[i].modulate = Color(0.5,0.5,0.5)
	nodeSlots[currentSlot].modulate = Color(1.5,1.5,1.5)
