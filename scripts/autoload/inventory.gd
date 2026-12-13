extends  Node

signal changed(item: String, amount: float)
signal oxygenDepleted
signal toolChanged
signal toolsChanged  #owned tools or hotbar slots changed
signal cashChanged
enum MINING_TOOL{
	LASER,
	DRILL,
	CUTTER,
}
const START_TOOL := "res://data/toolsResources/laser.tres"

var ownedTools: Array[ToolsData] = []

var slotCount := 3
var tools: Array[ToolsData] = []  #hotbar, one entry per slot (null = empty)



var currentTool:= MINING_TOOL.LASER:
	set(new):
		currentTool = new;
		toolChanged.emit()
var cash:int = 0:
	set(new_val):
		cash = clamp(new_val, 0, INT64_MAX)
		cashChanged.emit()
		
const BASE_OXYGEN := 100.0
const BASE_CAPACITY := 20
#these dont take inventory space
const FREE_ITEMS := ["rock"]

#calculated every time you read it, so upgrades apply instantly
var oxygenTankSize: float:
	get:
		return BASE_OXYGEN * Upgrades.oxygen_multiplier()

var capacity: int:
	get:
		return BASE_CAPACITY + Upgrades.extra_slots()

var oxygen: float:  #in seconds (filled in _ready)
	set(new_val):
		var was_empty := oxygen <= 0.0
		oxygen = clampf(new_val, 0.0, oxygenTankSize)
		#only once
		if oxygen <= 0.0 and not was_empty:
			get_tree().create_timer(5).timeout.connect(func():
				if oxygen <= 0:
					oxygenDepleted.emit()
				)

var energy: float = 100

#item name -> amount
var items: Dictionary = {}

func _ready() -> void:
	#here and not above, Upgrades doesnt exist yet when variables are created
	oxygen = oxygenTankSize
	#start with the laser in slot 1, the rest is bought in the shop
	tools.resize(slotCount)
	add_tool(load(START_TOOL))


#=== tools =====================================================================

#own a new tool and put it in the first free hotbar slot
func add_tool(tool: ToolsData) -> void:
	if tool in ownedTools:
		return
	ownedTools.append(tool)
	if not equip_tool(tool):
		toolsChanged.emit()


#put an owned tool in the first free hotbar slot (false = already there or no space)
func equip_tool(tool: ToolsData) -> bool:
	if tool in tools:
		return false
	var free := tools.find(null)
	if free == -1:
		return false
	tools[free] = tool
	toolsChanged.emit()
	return true


func unequip_slot(slot: int) -> void:
	tools[slot] = null
	toolsChanged.emit()


#=== items =====================================================================

#add (only what fits)
func add(item: String, amount: float) -> void:
	if item not in FREE_ITEMS:
		amount = minf(amount, space_left())
		if amount <= 0.0:
			return

	items[item] = get_amount(item) + amount
	changed.emit(item, items[item])

#remove (returns false if not enough)
func remove(item: String, amount: float = 1.0) -> bool:
	if not has(item, amount):
		return false

	items[item] -= amount
	if items[item] <= 0.001:  #float leftovers
		items.erase(item)

	changed.emit(item, get_amount(item))
	return true


#check
func has(item: String, amount: float = 1.0) -> bool:
	return get_amount(item) >= amount - 0.001


#get amount
func get_amount(item: String) -> float:
	return items.get(item, 0.0)


#space
func used_space() -> float:
	var used := 0.0
	for item in items:
		if item not in FREE_ITEMS:
			used += items[item]
	return used


func space_left() -> float:
	return capacity - used_space()
