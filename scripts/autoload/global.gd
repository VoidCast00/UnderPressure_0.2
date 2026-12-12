extends Node

signal loadDepthUI;  #shop transport -> pick depth -> then loadWaterEnviroment
signal loadWaterEnviroment;
signal loadShopEnviroment;
signal exitGame;
signal OrePickedUp(OreType: String);


var cave_tilemap:TileMapLayer
var mining_manager:MiningBlocksManager
var player: Player       #diver in the cave (set by the player, freed with the cave)
var anchor: Node2D       #anchor you swim to, to go back up (set by TransportUp)

#money you get for selling one of each material
#(money per second of mining goes up with rarity, see MINING_TIMES in MiningBlocksManager)
const SELL_PRICES := {
	"rock": 1,       # 3.3 $/s
	"iron": 4,       # 6.7 $/s
	"lapis": 7,      # 8.8 $/s
	"magmarine": 8,  # 8.9 $/s
	"gold": 10,      #10.0 $/s
	"amethyst": 12,  #13.3 $/s
	"fluorite": 15,  #13.6 $/s
	"ruby": 22,      #14.7 $/s
	"platinum": 28,  #14.0 $/s
	"osmium": 40,    #14.8 $/s
}

#icon for each material (same pictures as the dropped ore items)
const ITEM_ICONS := {
	"rock": preload("res://scenes/items/oreItem/StoneOreItem.png"),
	"iron": preload("res://scenes/items/oreItem/IronOreItem.png"),
	"lapis": preload("res://scenes/items/oreItem/LapisOreItem.png"),
	"magmarine": preload("res://scenes/items/oreItem/MagmarineOreItem.png"),
	"gold": preload("res://scenes/items/oreItem/GoldOreItem.png"),
	"amethyst": preload("res://scenes/items/oreItem/AmethystOreItem.png"),
	"fluorite": preload("res://scenes/items/oreItem/FluoriteOreItem.png"),
	"ruby": preload("res://scenes/items/oreItem/RubyOreItem.png"),
	"platinum": preload("res://scenes/items/oreItem/PlatinumOreItem.png"),
	"osmium": preload("res://scenes/items/oreItem/OsmiumOreItem.png"),
}

const DAYS_PER_QUOTA := 3

var quota:int = 200;
var day:int =  0; #for the start to start counting
var deadline:int = DAYS_PER_QUOTA;
var quotaCompletedAmount:int = 0;
var depthLevel := 0
var canPlayQoutaSound = false
const MAX_DEPTH_LEVEL := 1000 #same as the depth slider max

var tutorialDone := false

#set by the game manager in game.tscn
var shop_ui: Control
var loading_text: LoadingScreen
var quota_ui: Control



#=== quota =====================================================================

func quota_left() -> int:
	return maxi(quota - quotaCompletedAmount, 0)


func is_quota_met() -> bool:
	return quotaCompletedAmount >= quota


#pays up to amount, never more than you have or more than whats left
func pay_quota(amount: int) -> void:
	var paid := mini(mini(amount, Inventory.cash), quota_left())
	if paid <= 0:
		return
	Inventory.cash -= paid
	quotaCompletedAmount += paid
	if quotaCompletedAmount >= quota:
		canPlayQoutaSound = true
		


#quota paid -> double it and give a fresh deadline
func start_next_quota() -> void:
	quota =  int (quota * 1.5)
	deadline = day + DAYS_PER_QUOTA
	quotaCompletedAmount = 0
