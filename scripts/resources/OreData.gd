class_name OreData
extends Resource

#one material (one .tres per ore in data/ores/, loaded by the Ores autoload)
#to add an ore: duplicate a .tres here and change the values, nothing else to register
#(where it spawns is still in CaveManager.ORE_SPAWNS)

@export var id: String  #"gold", same name as in Inventory.items and the cave
@export var icon: Texture2D

@export var sell_price: int  #$ for one
@export var mining_time: float = 1.0  #seconds, before upgrades

@export var tool: Tools.MINING_TOOL  #tool it needs (drill can also mine every non crystal)
@export var is_crystal: bool  #drill can't mine crystals, they also grow differently in the cave

@export_group("Break sound")
@export var break_sound: AudioStream
@export var break_pitch: float = 1.0
