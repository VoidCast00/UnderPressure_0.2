class_name MiningBlocksManager
extends Node

#the tools call startMining() every frame while they hit a block, stopMining() when they let go
#this counts the mining time, then breaks the block and drops the ore
#everything you see and hear (crack, particles, sounds) is in MiningEffects, it listens to the signals

signal aimed(global_pos: Vector2)  #every startMining call, where the tool hits
signal started(cell: Vector2i, ore: String, correct_tool: bool)
signal progressed(cell: Vector2i, progress: float)  #0 -> 1
signal stopped
signal broke(cell: Vector2i, ore: String, global_pos: Vector2)

const DRILL_SLOWDOWN := 1.25  #drill mines almost everything, but slower
const WRONG_TOOL_BUS := &"WrongTool"  #muffled bus (low-pass) for when the tool can't mine the block

@export var cave: CaveManager
@export var items: Node2D  #dropped ores go here
@export var oreItemScene: PackedScene

var is_mining_correct_tool := true
var is_mining := false
var mining_cell := Vector2i.ZERO
var mining_type := ""
var mining_timer := 0.0


func _ready() -> void:
	Tools.toolChanged.connect(stopMining)
	Global.mining_manager = self
	Global.cave_tilemap = cave.caveTilemap


func _process(delta: float) -> void:
	if not is_mining or not is_mining_correct_tool:
		return

	mining_timer += delta
	var duration := mining_duration(mining_type)
	progressed.emit(mining_cell, mining_timer / duration)
	if mining_timer >= duration:
		_break_block()


#seconds to mine this ore with the tool in your hand
func mining_duration(ore: String) -> float:
	var duration := Ores.mining_time(ore) / Upgrades.mining_speed()
	if Tools.currentTool == Tools.MINING_TOOL.DRILL:
		duration *= DRILL_SLOWDOWN
	return duration


#wrong tool = the tool's own sound goes muffled (the tools call this every frame they mine)
#muffle_hz: everything above this gets cut, every tool passes its own (laser is high, drill is low)
#(the sound's normal bus is remembered the first time, so it goes back after)
func apply_tool_sound(sound: AudioStreamPlayer, muffle_hz: float) -> void:
	if not sound.has_meta("normal_bus"):
		sound.set_meta("normal_bus", sound.bus)
	if is_mining_correct_tool:
		sound.bus = sound.get_meta("normal_bus")
		return
	var bus := AudioServer.get_bus_index(WRONG_TOOL_BUS)
	var filter := AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter
	filter.cutoff_hz = muffle_hz
	sound.bus = WRONG_TOOL_BUS


#start (or keep) mining the block at this global position
func startMining(global_pos: Vector2) -> void:
	var cell := cave.caveTilemap.local_to_map(cave.caveTilemap.to_local(global_pos))
	aimed.emit(global_pos)

	#already mining this cell
	if is_mining and cell == mining_cell:
		return

	#nothing there
	if cave.caveTilemap.get_cell_source_id(cell) == -1:
		stopMining()
		return

	mining_cell = cell
	mining_type = cave.ores.get(cell, "rock")
	mining_timer = 0.0
	is_mining = true
	is_mining_correct_tool = Ores.can_mine(mining_type, Tools.currentTool)
	started.emit(cell, mining_type, is_mining_correct_tool)


func stopMining() -> void:
	is_mining = false
	mining_cell = Vector2i.ZERO
	mining_type = ""
	mining_timer = 0.0
	stopped.emit()


#block is mined: drop the ore, remove the tile
func _break_block() -> void:
	var pos := cave.oreTilemap.to_global(cave.oreTilemap.map_to_local(mining_cell))

	var item: OreItem = oreItemScene.instantiate()
	item.oreType = mining_type
	items.add_child(item)
	item.global_position = pos
	item.linear_velocity = Vector2.from_angle(randf() * TAU) * randf_range(10.0, 100.0)
	item.global_rotation = randf() * TAU
	item.angular_velocity = randf() * TAU * 1.5

	broke.emit(mining_cell, mining_type, pos)
	cave.remove_cells([mining_cell])
	stopMining()
