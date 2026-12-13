extends Node

#every material in the game, loaded from the OreData files in data/ores/
#use this for anything about an ore: price, icon, mining time, which tool mines it

const FOLDER := "res://data/ores/"

var all := {}  #id -> OreData


#_init and not _ready, so other autoloads can already use it in their _ready
func _init() -> void:
	for file in ResourceLoader.list_directory(FOLDER):
		if file.ends_with(".tres"):
			var ore: OreData = load(FOLDER + file)
			all[ore.id] = ore


func get_ore(id: String) -> OreData:
	return all.get(id)


func price(id: String) -> int:
	return all[id].sell_price if all.has(id) else 0


func icon(id: String) -> Texture2D:
	return all[id].icon if all.has(id) else null


func mining_time(id: String) -> float:
	return all[id].mining_time if all.has(id) else 1.0


func is_crystal(id: String) -> bool:
	return all.has(id) and all[id].is_crystal


#drill: everything except crystals
#laser and cutter: only ores that have them as their tool
func can_mine(id: String, tool: Tools.MINING_TOOL) -> bool:
	if not all.has(id):
		return false
	if tool == Tools.MINING_TOOL.DRILL:
		return not all[id].is_crystal
	return all[id].tool == tool
