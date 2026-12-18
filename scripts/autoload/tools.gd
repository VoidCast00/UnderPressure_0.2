extends Node

#mining tools: which ones you own, what's in the hotbar, what's in your hand
#(the tool data itself is in data/tools/*.tres, buying is in Upgrades)

signal toolChanged   #the tool in your hand changed
signal toolsChanged  #owned tools or hotbar slots changed

enum MINING_TOOL {
	LASER,
	DRILL,
	CUTTER,
}

const START_TOOL := "res://data/tools/laser.tres"

var ownedTools: Array[ToolsData] = []
var slotCount := 3
var hotbar: Array[ToolsData] = []  #one entry per slot (null = empty)

var currentTool := MINING_TOOL.LASER:
	set(new):
		currentTool = new
		toolChanged.emit()



func _ready() -> void:
	#start with the laser in slot 1, the rest is bought in the shop
	hotbar.resize(slotCount)
	add_tool(load(START_TOOL))


#own a new tool and put it in the first free hotbar slot
func add_tool(tool: ToolsData) -> void:
	if tool in ownedTools:
		return
	ownedTools.append(tool)
	if not equip_tool(tool):
		toolsChanged.emit()


#put an owned tool in the first free hotbar slot (false = already there or no space)
func equip_tool(tool: ToolsData) -> bool:
	if tool in hotbar:
		return false
	var free := hotbar.find(null)
	if free == -1:
		return false
	hotbar[free] = tool
	toolsChanged.emit()
	return true


func unequip_slot(slot: int) -> void:
	hotbar[slot] = null
	toolsChanged.emit()
