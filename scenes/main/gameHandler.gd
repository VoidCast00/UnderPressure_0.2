extends Node

#runs the game loop: main menu -> shop -> pick depth -> dive -> shop ...
#swaps environments inside the SubViewport and shows / hides the UI for each step

#environments
@export var sub_viewport: SubViewport
@export var WaterEnviroment: PackedScene
@export var ShopEnviroment: PackedScene

#ui (all inside UI in game.tscn)
@export var main_menu: Control
@export var pause: Control
@export var oxygen_gauge: OxygenGauge
@export var depth: Control
@export var loading: LoadingScreen
@export var lost_quota: Control
@export var death: Control
@export var shop_ui: Control
@export var quota_ui: Control
@export var tools_inventory: Control
@export var depth_label: Label
@export var game_manager: Node


#current environment
var current_env: Node = null
var is_loading := false
var waiting_after_death := false #death screen is waiting for any key
var has_dived := false #false until the first dive starts (the game also starts in the shop)

const MIN_LOADING_TIME := 1.0 #seconds the loading screen stays up at least


func _ready() -> void:
	#environments look these up through Global
	Global.shop_ui = shop_ui
	Global.quota_ui = quota_ui
	Global.loading_text = loading

	tools_inventory.hide() #visible in the editor, only shown in game while diving
	Inventory.oxygenDepleted.connect(killPlayer)
	pause.resume.connect(switchPause)
	Global.loadDepthUI.connect(loadDepthUi)
	Global.loadWaterEnviroment.connect(loadWaterEnviroment)
	Global.loadShopEnviroment.connect(loadShopEnviroment)
	Global.exitGame.connect(exitGame)


#after dying: any key / click closes the death screen and goes back to the shop
#(_input, not _unhandled_input, because the death screen eats mouse clicks)
func _input(event: InputEvent) -> void:
	if not waiting_after_death or not event.is_pressed() or event.is_echo():
		return
	if not (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton):
		return
	waiting_after_death = false
	get_viewport().set_input_as_handled()
	death.hide()
	death.get_node("PressAnyKey").hide()
	Global.loadShopEnviroment.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("esc"):
		return
	if main_menu.visible:
		return
	#esc closes an open menu first (same as E), only pauses when nothing is open
	for ui in [shop_ui, quota_ui, depth]:
		if ui.visible:
			ui.hide()
			return
	switchPause()


#=== game flow =================================================================

func loadDepthUi() -> void:
	main_menu.hide()
	depth.visible = not depth.visible #E at the boat again closes it


func loadWaterEnviroment() -> void:
	main_menu.hide()
	depth.hide()
	oxygen_gauge.show()
	tools_inventory.show()
	depth_label.show()
	has_dived = true
	loading.show_message("Loading...", "Quota: %d" % Global.quota)

	var days_left := Global.deadline - Global.day
	if Global.is_quota_met():
		Global.start_next_quota()
		loading.show_message("Loading...", "Quota: %d" % Global.quota)
		load_env(WaterEnviroment)
	elif days_left == 0:
		loseQuota()
	else:
		Global.day += 1
		load_env(WaterEnviroment)


func loadShopEnviroment() -> void:
	#back up from the first dive: the dive hints are over, the shop gets a sell arrow once
	if has_dived and Global.firstDive:
		Global.firstDive = false
		Global.showSellHint = true

	var days_left := Global.deadline - Global.day
	var text := "1. day remeaning" if days_left == 1 else "%d. days remaning" % days_left
	loading.show_message(text, "Quota: %d" % Global.quota)
	main_menu.hide()
	oxygen_gauge.hide()
	tools_inventory.hide()
	depth_label.hide()
	await get_tree().create_timer(2.0).timeout
	load_env(ShopEnviroment)


#=== endings ===================================================================

func killPlayer() -> void:
	Inventory.items.clear()
	
	unload()
	death.show()
	#give them time to read, then let any key continue
	await get_tree().create_timer(2.5).timeout
	death.get_node("PressAnyKey").show()
	waiting_after_death = true


func loseQuota() -> void:
	lost_quota.show()
	var sound: AudioStreamPlayer = main_menu.main_menu_soundtrack
	sound.play()
	sound.pitch_scale = 0.8
	unload()


func exitGame() -> void:
	get_tree().quit()


func switchPause() -> void:
	pause.visible = not pause.visible
	get_tree().paused = pause.visible


#=== environments ==============================================================

func unload() -> void:
	if current_env:
		current_env.queue_free()


func load_env(scene: PackedScene) -> void:
	if not scene:
		push_error("no environment scene")
		return
	if is_loading:
		return
	is_loading = true

	loading.show()
	var shown_at := Time.get_ticks_msec()

	#make sure the loading screen is actually drawn before the heavy work starts
	#(process_frame fires before rendering, so the old screen would stay frozen instead)
	for i in 2:
		if DisplayServer.get_name() == "headless": #nothing gets drawn there
			await get_tree().process_frame
		else:
			await RenderingServer.frame_post_draw

	unload()

	#add new
	current_env = scene.instantiate()
	sub_viewport.add_child.call_deferred(current_env)

	#wait until loaded
	await current_env.ready
	await get_tree().process_frame

	#keep it up long enough to read, even if loading was quick
	var left := MIN_LOADING_TIME - (Time.get_ticks_msec() - shown_at) / 1000.0
	if left > 0.0:
		await get_tree().create_timer(left).timeout

	loading.hide()
	is_loading = false
