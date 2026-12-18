extends Node

signal bought(id: String)

# +60% each upgrade level
const COST_GROWTH := 1.6

#all upgrades
#id = Trigger_Effect   (None = always on)
#value = default + per_upgrade * level
#not bought (level 0) -> value is "default", so the upgrade does nothing
#once = hide from the shop after buying
const ALL := {
	#--- always on ---
	"None_Mining": {
		"name": "Sharper Laser",
		"desc": "+15% mining speed per level.",
		"cost": 40,
		"max_level": 5,
		"default": 1.0,  #multiplier
		"per_upgrade": 0.15,
	},
	"None_Speed": {
		"name": "Bigger fins",
		"desc": "+10% movement speed per level.",
		"cost": 40,
		"max_level": 5,
		"default": 1.0,  #multiplier
		"per_upgrade": 0.1,
	},
	"None_Oxygen": {
		"name": "More O2 Presure",
		"desc": "+10% oxygen capacity per level.",
		"cost": 50,
		"max_level": 5,
		"default": 1.0,  #multiplier
		"per_upgrade": 0.1,
	},
	"None_InventoryCap": {
		"name": "Resource Compresion",
		"desc": "+3 material slots per level.",
		"cost": 60,
		"max_level": 5,
		"default": 0.0,  #extra slots
		"per_upgrade": 3.0,
	},
	"None_Fortune": {
		"name": "Silk Touch",
		"desc": "Every time you mine, +10% chance per level for +1 drop.",
		"cost": 250,
		"max_level": 3,
		"default": 0.0,  #chance
		"per_upgrade": 0.1,
	},
	"None_DeadLine": {
		"name": "Extension",
		"desc": "When bought, the current deadline will extend by 1 day. This item will never appear afterwards.",
		"cost": 150,
		"max_level": 1,
		"default": 0.0,  #days
		"per_upgrade": 1.0,
		"once": true,
	},
}
#once = bought one time and kept forever (the button shows "Owned" after that)
const Items := {
	"Glowstick": {
		"name": "Glowstick",
		"desc": "Emit green light on small radius and have basic physics",
		"cost": 3,
	},
	"Flashlight": {
		"name": "Flashlight",
		"desc": "Lights up where you point the mouse. Buy once, works on every dive.",
		"cost": 150,
		"once": true,
	},
}

#tools sold in the shop (Items & Tools page), what they mine is decided by Ores.can_mine
const TOOLS := {
	"laser": {"cost": 0, "path": "res://data/tools/laser.tres"},
	"drill": {"cost": 300, "path": "res://data/tools/drill.tres"},
	"cutter": {"cost": 500, "path": "res://data/tools/cutter.tres"},
}

#id -> level
var upgradeItems := {}
#items from Items with "once" that were bought (id -> true)
var ownedItems := {}

#current value of an upgrade
func value(id: String) -> float:
	var data: Dictionary = ALL[id]
	return data["default"] + data["per_upgrade"] * get_level(id)

func get_level(id: String) -> int:
	return upgradeItems.get(id, 0)

func get_cost(id: String) -> int:
	return int(ALL[id]["cost"] * pow(COST_GROWTH, get_level(id)))


func is_maxed(id: String) -> bool:
	return get_level(id) >= ALL[id]["max_level"]


func can_buy(id: String) -> bool:
	return not is_maxed(id) and Inventory.cash >= get_cost(id)


func buy(id: String) -> bool:
	if not can_buy(id):
		return false

	Inventory.cash -= get_cost(id)
	upgradeItems[id] = get_level(id) + 1

	#instant effects
	match id:
		"None_DeadLine":
			Global.deadline += 1

	bought.emit(id)
	return true


#=== items =====================================================================

func owns_item(id: String) -> bool:
	return ownedItems.has(id)


func can_buy_item(id: String) -> bool:
	return not owns_item(id) and Inventory.cash >= Items[id]["cost"]


func buy_item(id: String) -> bool:
	if not can_buy_item(id):
		return false

	Inventory.cash -= Items[id]["cost"]
	if Items[id].get("once", false):
		ownedItems[id] = true
	bought.emit(id)
	return true


#=== tools =====================================================================

func tool_data(id: String) -> ToolsData:
	return load(TOOLS[id]["path"])


func owns_tool(id: String) -> bool:
	return tool_data(id) in Tools.ownedTools


func can_buy_tool(id: String) -> bool:
	return not owns_tool(id) and Inventory.cash >= TOOLS[id]["cost"]


func buy_tool(id: String) -> bool:
	if not can_buy_tool(id):
		return false

	Inventory.cash -= TOOLS[id]["cost"]
	Tools.add_tool(tool_data(id))
	bought.emit(id)
	return true


#stats (everything that changes a stat is added up here)
func mining_speed() -> float:
	return value("None_Mining")


func move_speed() -> float:
	return value("None_Speed")


func oxygen_multiplier() -> float:
	return value("None_Oxygen")


func extra_slots() -> int:
	return int(value("None_InventoryCap"))


#triggers
func _on_mined(type: String) -> void:
	_roll_drop(type, "None_Fortune", 1)


#chance for extra drops
func _roll_drop(type: String, id: String, amount: int) -> void:
	if randf() < value(id):
		#add directly, emitting Global.mined again would trigger all upgrades again
		Inventory.add(type, amount)

