extends Node2D

#in-cave tutorial: a pulsing ring + short hint on a block near the diver
#  1. laser: ring in the MIDDLE of a 3x3 wall, so the player aims at it, the blocks in front break first,
#     then the marked one -> shows you don't have to aim precisely, whatever the laser touches first gets mined
#  2. drill (once bought and in the hotbar): ring on the closest block touching open water,
#     the drill is short so it has to be something you can swim right up to
#a step is done when the marked block is mined with that tool
#a step only counts as done when it's actually done (dying before that shows it again next dive)
#both steps use the same marker (LaserTutorial + its Label), the text changes per step

#tiles around the diver to look for a block to point at (about what the camera shows, so the ring is on screen)
const SEARCH_X := 9
const SEARCH_Y := 5
const RETARGET_TIME := 0.3  #seconds between looking for a better block
const PULSE_SPEED := 4.0

#done_flag: var in Global that remembers it's done
#inside: true = middle of a 3x3 wall, false = closest block touching water
var steps := [
	{
		"done_flag": "laserTutorialDone",
		"tool": Tools.MINING_TOOL.LASER,
		"data": "res://data/tools/laser.tres",
		"hint": "🖱️Hold LMB to mine",
		"inside": true,
	},
	{
		"done_flag": "drillTutorialDone",
		"tool": Tools.MINING_TOOL.DRILL,
		"data": "res://data/tools/drill.tres",
		"hint": "🖱️Get close, hold LMB",
		"inside": false,
	},
]

const NEIGHBOURS: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

@onready var marker: Sprite2D = $LaserTutorial
@onready var label: Label = $LaserTutorial/Label

var step: Dictionary = {}  #current step from steps (empty = nothing left to show)
var target := Vector2i.ZERO
var has_target := false
var retarget_timer := 0.0
var time := 0.0


func _ready() -> void:
	marker.hide()
	#own canvas layer that follows the camera: the cave's darkness (CanvasModulate) and the light shadows
	#only affect their own canvas, so the ring + text stay readable even on a block inside the wall
	var layer := CanvasLayer.new()
	layer.follow_viewport_enabled = true
	add_child(layer)
	marker.reparent(layer)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH  #longer text stays centered on the ring

	Global.mining_manager.broke.connect(_on_block_broke)
	Tools.toolChanged.connect(_update_text)
	_next_step()


func _process(delta: float) -> void:
	if step.is_empty() or not is_instance_valid(Global.player):
		return

	#pulse the ring, not the text
	time += delta
	marker.self_modulate.a = 0.6 + 0.4 * sin(time * PULSE_SPEED)

	retarget_timer -= delta
	if retarget_timer <= 0.0:
		retarget_timer = RETARGET_TIME
		_retarget()


#=== steps =====================================================================

#first step that isn't done yet and can be shown, or hide everything
func _next_step() -> void:
	step = {}
	for s in steps:
		if Global.get(s["done_flag"]):
			continue
		if _hotbar_slot(s) == -1:
			continue  #not bought / not in the hotbar yet (drill), check again next dive
		step = s
		break

	has_target = false
	retarget_timer = 0.0
	if step.is_empty():
		marker.hide()
		set_process(false)
		return
	_update_text()


#done when the marked block breaks (blocks in front of it don't count yet)
func _on_block_broke(cell: Vector2i, _ore: String, _pos: Vector2) -> void:
	if step.is_empty() or Tools.currentTool != step["tool"]:
		return
	if not has_target or cell != target:
		return
	Global.set(step["done_flag"], true)
	_next_step()  #laser done -> drill can follow right away in the same dive


#tool not in hand yet -> tell which key, otherwise how to use it
func _update_text() -> void:
	if step.is_empty():
		return
	if Tools.currentTool == step["tool"]:
		label.text = step["hint"]
	else:
		var data: ToolsData = load(step["data"])
		label.text = "Press %d for %s" % [_hotbar_slot(step) + 1, data.toolName]


#hotbar index of the step's tool (-1 = not in the hotbar)
func _hotbar_slot(s: Dictionary) -> int:
	return Tools.hotbar.find(load(s["data"]))


#=== marker ====================================================================

#closest good block, but keeps pointing at the same one while it's still there and on screen
#(so it doesn't jump around while you mine your way to it)
func _retarget() -> void:
	var tilemap := Global.cave_tilemap
	var center := tilemap.local_to_map(tilemap.to_local(Global.player.global_position))

	var keep := has_target and _can_break(target) \
		and absi(target.x - center.x) <= SEARCH_X and absi(target.y - center.y) <= SEARCH_Y
	if not keep:
		has_target = false
		var best_dist := INF
		for x in range(-SEARCH_X, SEARCH_X + 1):
			for y in range(-SEARCH_Y, SEARCH_Y + 1):
				var cell := center + Vector2i(x, y)
				var dist := Vector2(x, y).length_squared()
				if dist < best_dist and _is_good_target(cell):
					target = cell
					has_target = true
					best_dist = dist

	marker.visible = has_target
	if has_target:
		marker.global_position = tilemap.to_global(tilemap.map_to_local(target))


func _is_good_target(cell: Vector2i) -> bool:
	return _is_wall_middle(cell) if step["inside"] else _is_surface(cell)


#middle of a 3x3 the tool can fully mine, with open water right outside one side:
#  .  #  #  #
#  .  #  X  #     wherever the player aims around the ring, the laser first hits something it can break
#  .  #  #  #
func _is_wall_middle(cell: Vector2i) -> bool:
	for x in range(-1, 2):
		for y in range(-1, 2):
			if not _can_break(cell + Vector2i(x, y)):
				return false
	for d in NEIGHBOURS:
		if not _is_solid(cell + d * 2):
			return true
	return false


#a block the tool can mine with open water next to it (the drill has to touch it)
func _is_surface(cell: Vector2i) -> bool:
	if not _can_break(cell):
		return false
	for d in NEIGHBOURS:
		if not _is_solid(cell + d):
			return true
	return false


#there is a block here and the step's tool can mine it
func _can_break(cell: Vector2i) -> bool:
	return _is_solid(cell) and Ores.can_mine(_ore_at(cell), step["tool"])


func _is_solid(cell: Vector2i) -> bool:
	return Global.cave_tilemap.get_cell_source_id(cell) != -1


func _ore_at(cell: Vector2i) -> String:
	return Global.mining_manager.cave.ores.get(cell, "rock")
