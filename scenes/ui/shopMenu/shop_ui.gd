extends Control

#shop: home (3 big buttons) -> Upgrades / Items & Tools (-> Equipment) / Sell
#every page sits in the same frame, the header has back, title and cash

const basePosMoneyParticlePos: Vector2 = Vector2(920, 510)

const TITLES := {
	"home": "Shop",
	"upgrades": "Upgrades",
	"items": "Items & Tools",
	"equipment": "Equipment",
	"sell": "Sell",
}
#where "< Back" goes (anything not listed goes home)
const BACK_TO := {"equipment": "items"}

@export var UPGRADE_OBJECT: PackedScene
@export var sellMaterialScene: PackedScene
@export var BuyItem: PackedScene
@export var toolCard: PackedScene
@export var detailedSellItem: PackedScene

@onready var MoneyParticle: RigidBody2D = $MoneyParticle
@onready var cashParticleText: Label = $MoneyParticle/Cash
@onready var sell_all_sound: AudioStreamPlayer = $SellAllSound

@onready var back: AnimatedButton = %Back
@onready var title: Label = %Title
@onready var cash_label: Label = %CashLabel
@onready var pages := {
	"home": %Home,
	"upgrades": %Upgrades,
	"items": %Items,
	"equipment": %Equipment,
	"sell": %Sell,
}

@onready var upgradesList: VBoxContainer = %UpgradesList
@onready var toolCards: HBoxContainer = %ToolCards
@onready var itemsList: VBoxContainer = %ItemsList
@onready var sellItemList: VBoxContainer = %SellItemList
@onready var nothing_to_sell: Label = %NothingToSell
@onready var sell_total: Label = %SellTotal
@onready var sellAllButton: AnimatedButton = %SellAll
@onready var detail: PanelContainer = %Detail
@onready var detail_placeholder: Label = %DetailPlaceholder

var current_page := "home"
var money_tween: Tween


func _ready() -> void:
	%UpgradesButton.pressed.connect(show_page.bind("upgrades"))
	%ItemsButton.pressed.connect(show_page.bind("items"))
	%SellButton.pressed.connect(show_page.bind("sell"))
	%EquipmentButton.pressed.connect(show_page.bind("equipment"))
	back.pressed.connect(go_back)
	sellAllButton.pressed.connect(sellAll)
	Inventory.cashChanged.connect(_update_cash)
	#opening the shop always starts on the home page
	visibility_changed.connect(func(): if visible: show_page("home"))

	for id in Upgrades.ALL:
		var upgradeItem: UpgradeObjUI = UPGRADE_OBJECT.instantiate()
		upgradeItem.id = id
		upgradesList.add_child(upgradeItem)

	for id in Upgrades.TOOLS:
		var card: ToolCardUI = toolCard.instantiate()
		card.id = id
		toolCards.add_child(card)

	for id in Upgrades.Items:
		var Item: BuyingObjUI = BuyItem.instantiate()
		Item.itemName = str(Upgrades.Items[id]["name"])
		Item.description = str(Upgrades.Items[id]["desc"])
		Item.sellAmount = float(Upgrades.Items[id]["cost"])
		itemsList.add_child(Item)

	show_page("home")
	_update_cash()


#=== pages =====================================================================

func show_page(page: String) -> void:
	current_page = page
	for key in pages:
		pages[key].visible = key == page
	back.visible = page != "home"
	title.text = TITLES[page]
	if page == "sell":
		updateSellItemList()


func go_back() -> void:
	show_page(BACK_TO.get(current_page, "home"))


func _update_cash() -> void:
	cash_label.text = "%d$" % Inventory.cash


#=== sell ======================================================================

func updateSellItemList() -> void:
	for child in sellItemList.get_children():
		child.queue_free()
	_clear_detail()

	for item in Inventory.items:
		var itemObj: ItemObjUI = sellMaterialScene.instantiate()
		itemObj.itemCount = Inventory.items[item]
		itemObj.itemName = str(item)
		itemObj.sellAmount = Global.SELL_PRICES.get(item, 0)
		itemObj.parent = self
		sellItemList.add_child(itemObj)
	_update_sell_total()


func showItemDetailed(item) -> void:
	_clear_detail()
	detail_placeholder.hide()
	var itemObj: ItemsDetailed = detailedSellItem.instantiate()
	itemObj.itemName = item.itemName
	itemObj.sellAmount = item.sellAmount
	itemObj.itemCount = item.itemCount
	itemObj.parent = self
	itemObj.grandparent = item
	detail.add_child(itemObj)


#called by the detail panel after it sold its item
func itemSold() -> void:
	_clear_detail()
	_update_sell_total()


func _clear_detail() -> void:
	for child in detail.get_children():
		if child != detail_placeholder:
			child.queue_free()
	detail_placeholder.show()


func _sell_value() -> int:
	var total := 0
	for item in Inventory.items:
		total += roundi(Inventory.items[item] * Global.SELL_PRICES.get(item, 0))
	return total


func _update_sell_total() -> void:
	var empty := Inventory.items.is_empty()
	nothing_to_sell.visible = empty
	sellAllButton.disabled = empty
	sell_total.text = "" if empty else "total %d$" % _sell_value()


func sellAll() -> void:
	if Inventory.items.is_empty():
		return

	var storedCash := _sell_value()
	for item in Inventory.items.keys():
		Inventory.remove(str(item), Inventory.items[item])
	for i in sellItemList.get_children():
		i.queue_free()
	_clear_detail()
	Inventory.cash += storedCash
	spawnMoneyParticle(storedCash)
	sell_all_sound.play()
	_update_sell_total()


#=== money popup ===============================================================

func spawnMoneyParticle(sell_value: int) -> void:
	#reset
	if money_tween:
		money_tween.kill()
	MoneyParticle.show()
	MoneyParticle.position = basePosMoneyParticlePos
	MoneyParticle.scale = Vector2.ZERO
	MoneyParticle.rotation = deg_to_rad(randf_range(-10, 10))
	MoneyParticle.modulate.a = 1.0

	money_tween = create_tween()

	#pop in with overshoot
	money_tween.tween_property(MoneyParticle, "scale", Vector2.ONE, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	#count up the number
	money_tween.parallel().tween_method(_set_cash_text, 0.0, float(sell_value), 0.7) \
		.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)

	#float up fast then slow
	money_tween.parallel().tween_property(MoneyParticle, "position:y", basePosMoneyParticlePos.y - 120, 1.2) \
		.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)

	#wobble back straight
	money_tween.parallel().tween_property(MoneyParticle, "rotation", 0.0, 0.9) \
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	#fade out and shrink
	money_tween.tween_property(MoneyParticle, "modulate:a", 0.0, 0.4).set_delay(0.3)
	money_tween.parallel().tween_property(MoneyParticle, "scale", Vector2(0.8, 0.8), 0.4)

	#done
	money_tween.tween_callback(MoneyParticle.hide)


func _set_cash_text(value: float) -> void:
	cashParticleText.text = "%d$" % roundi(value)
