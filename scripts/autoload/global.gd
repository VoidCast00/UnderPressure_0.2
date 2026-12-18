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

#material data (prices, icons, mining times) is in the Ores autoload / data/ores/

const DAYS_PER_QUOTA := 3
var firstDive:bool = true  #set to false by the game manager when you come back up from the first dive
#first-dive hints: "press Tab" (hud.gd) and the sell arrow over the shop (shop.gd)
var inventoryHintDone := false
var showSellHint := false
var quota:int = 200;
var day:int =  0; #for the start to start counting
var deadline:int = DAYS_PER_QUOTA;
var quotaCompletedAmount:int = 0;
var depthLevel := 0
var canPlayQoutaSound = false
const MAX_DEPTH_LEVEL := 1000 #same as the depth slider max
var meters_per_tile := 1.0  #1 tile down = this many meters deeper (used by the player)

var MainMenuTutorialDone := false
#in-cave tutorial steps (scenes/cave/tutorial.gd), true once the player mined a block with that tool
var laserTutorialDone := false
var drillTutorialDone := false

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
