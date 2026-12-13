class_name MiningBlocksManager
extends Node


#the player calls startMining() / stopMining()
#this counts the mining time, then breaks the block and gives the ore

#seconds to mine each material
const MINING_TIMES := {
	"rock": 0.3,
	"iron": 0.6,
	"lapis": 0.8,
	"magmarine": 0.9,
	"gold": 1.0,
	"amethyst": 0.4,
	"fluorite": 1.1,
	"ruby": 0.7,
	"platinum": 2.0,
	"osmium": 2.7,
}

#if something can be mined by laser automaticly by drill too 
const ORE_CORRECT_MININGTYPE := {
	"rock": Inventory.MINING_TOOL.LASER,
	"iron": Inventory.MINING_TOOL.LASER,
	"lapis": Inventory.MINING_TOOL.LASER,
	"magmarine": Inventory.MINING_TOOL.LASER,
	"gold": Inventory.MINING_TOOL.LASER,
	"amethyst": Inventory.MINING_TOOL.CUTTER,
	"fluorite": Inventory.MINING_TOOL.DRILL,
	"ruby": Inventory.MINING_TOOL.CUTTER,
	"platinum": Inventory.MINING_TOOL.DRILL,
	"osmium": Inventory.MINING_TOOL.DRILL,
}


#crack overlay while mining (one png per stage, 32x32, redraw them if you want)
const CRACK_STAGES := [
	"res://scenes/caveGenerator/crack/crack_0.png",
	"res://scenes/caveGenerator/crack/crack_1.png",
	"res://scenes/caveGenerator/crack/crack_2.png",
	"res://scenes/caveGenerator/crack/crack_3.png",
	"res://scenes/caveGenerator/crack/crack_4.png",
]
const CRACK_SHADER := "res://scenes/caveEnviroment/crack_mask.gdshader"

@export var cave: CaveManager

@export var block_break: AudioStreamPlayer
@export var iron_break: AudioStreamPlayer
@export var gold_break: AudioStreamPlayer
@export var amethist_break: AudioStreamPlayer
@export var ruby_break: AudioStreamPlayer
@export var osmium_break: AudioStreamPlayer
#new ores: empty slot = uses iron_break (with its own pitch below) until they get their own sound
@export var lapis_break: AudioStreamPlayer
@export var platinum_break: AudioStreamPlayer
@export var fluorite_break: AudioStreamPlayer
@export var magmarine_break: AudioStreamPlayer

@export var miningParticle: CPUParticles2D
@export var wrongToolMiningParticle: CPUParticles2D
@export var after_break_par: CPUParticles2D

@onready var break_sounds := {
	"rock": block_break,
	"iron": iron_break,
	"gold": gold_break,
	"amethyst": amethist_break,
	"ruby": ruby_break,
	"osmium": osmium_break,
	"lapis": lapis_break,
	"platinum": platinum_break,
	"fluorite": fluorite_break,
	"magmarine": magmarine_break,
}

const BREAK_PITCH := {
	"lapis": 0.85,
	"platinum": 1.3,
	"fluorite": 1.15,
	"magmarine": 0.7,
}

@export var items: Node2D
@export var oreItemScene:PackedScene 


var is_mining_correct_tool:= true
var is_mining := false
var mining_cell := Vector2i.ZERO
var mining_type := ""
var mining_timer := 0.0

#crack sprite on top of the block being mined (made in _ready)
var crack: Sprite2D
var crack_textures: Array[Texture2D] = []


func _ready() -> void:
	Inventory.toolChanged.connect(func(): stopMining())
	Global.mining_manager = self
	Global.cave_tilemap = cave.caveTilemap
	for path in CRACK_STAGES:
		crack_textures.append(load(path))

	var mat := ShaderMaterial.new()
	mat.shader = load(CRACK_SHADER)

	crack = Sprite2D.new()
	crack.material = mat
	crack.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crack.z_index = 2  #above the ore tilemap (z 1)
	crack.hide()
	#child of the cave tilemap so it moves/scales with it
	cave.caveTilemap.add_child.call_deferred(crack)


func _process(delta: float) -> void:
	if not is_mining:
		return
	
	if !is_mining_correct_tool:
		return
		
	mining_timer += delta
	var duration: float;
	if Inventory.currentTool == Inventory.MINING_TOOL.DRILL:
		duration = MINING_TIMES.get(mining_type, 1.0) / Upgrades.mining_speed() * 1.25
		
	else:
		duration = MINING_TIMES.get(mining_type, 1.0) / Upgrades.mining_speed()

	#crack stage from mining progress
	var stage := mini(int(mining_timer / duration * crack_textures.size()), crack_textures.size() - 1)
	crack.texture = crack_textures[stage]
	
	if mining_timer < duration:
		return

	#block is mined!!!!!!!!!=====================================================================
	var item :OreItem= oreItemScene.instantiate()
	item.oreType = mining_type          
	items.add_child(item)
	item.global_position = cave.oreTilemap.to_global(cave.oreTilemap.map_to_local(mining_cell))
	item.linear_velocity = Vector2.from_angle(randf() * TAU) * randf_range(10.0, 100.0)
	item.global_rotation = randf() * TAU
	item.angular_velocity = randf() * TAU * 1.5


	
	var sound: AudioStreamPlayer = break_sounds.get(mining_type)
	if not sound:
		sound = iron_break
	if sound:
		sound.pitch_scale = BREAK_PITCH.get(mining_type, 1.0) * randf_range(0.8, 1.2)
		sound.play()

	cave.remove_cells([mining_cell])
	stopMining()


#start (or keep) mining the block at this global position
func startMining(global_pos: Vector2) -> void:
	var cell := cave.caveTilemap.local_to_map(cave.caveTilemap.to_local(global_pos))

	#particles follow the laser tip every frame
	miningParticle.global_position = global_pos
	wrongToolMiningParticle.global_position = global_pos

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
	_show_crack(cell)

	#right tool = big sparks, wrong tool = small dust (block won't break)
	#(swapped on purpose: players read the big sparks as "this is working")
	is_mining_correct_tool = can_mine(mining_type, Inventory.currentTool)
	miningParticle.emitting = not is_mining_correct_tool
	wrongToolMiningParticle.emitting = is_mining_correct_tool


#drill: everything except crystals
#laser: only what ORE_CORRECT_MININGTYPE gives to the laser
#cutter: only what ORE_CORRECT_MININGTYPE gives to the cutter
func can_mine(type: String, tool: Inventory.MINING_TOOL) -> bool:
	match tool:
		Inventory.MINING_TOOL.DRILL:
			return not type in CaveManager.CRYSTALS
		_:
			return ORE_CORRECT_MININGTYPE.get(type) == tool


func stopMining() -> void:
	crack.hide()
	miningParticle.emitting = false
	wrongToolMiningParticle.emitting = false
	breakPar(miningParticle.global_position)
	is_mining = false
	
	mining_cell = Vector2i.ZERO
	mining_type = ""
	mining_timer = 0.0


func breakPar(position: Vector2) -> void:
	after_break_par.global_position = position
	after_break_par.emitting = true


#=== crack overlay =============================================================

#puts the crack on this cell and tells the shader the tile shape to cut it to
func _show_crack(cell: Vector2i) -> void:
	var mat := crack.material as ShaderMaterial
	_set_crack_mask(mat, "rock", cave.caveTilemap, cell)

	var has_ore := cave.oreTilemap.get_cell_source_id(cell) != -1
	mat.set_shader_parameter("has_ore", has_ore)
	if has_ore:
		_set_crack_mask(mat, "ore", cave.oreTilemap, cell)

	crack.position = cave.caveTilemap.map_to_local(cell)
	crack.texture = crack_textures[0]
	crack.show()


#where this cells tile is inside its png (works for rock, ores and 2x2 crystals)
func _set_crack_mask(mat: ShaderMaterial, prefix: String, layer: TileMapLayer, cell: Vector2i) -> void:
	var source := layer.tile_set.get_source(layer.get_cell_source_id(cell)) as TileSetAtlasSource
	var tex_size := Vector2(source.texture.get_size())
	var rect := Rect2(source.get_tile_texture_region(layer.get_cell_atlas_coords(cell)))
	mat.set_shader_parameter(prefix + "_tex", source.texture)
	mat.set_shader_parameter(prefix + "_region", Vector4(
		rect.position.x / tex_size.x, rect.position.y / tex_size.y,
		rect.size.x / tex_size.x, rect.size.y / tex_size.y))
