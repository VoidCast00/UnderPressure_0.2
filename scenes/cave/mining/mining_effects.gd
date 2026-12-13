class_name MiningEffects
extends Node

#what you see and hear while mining: crack overlay, particles, break sound
#only listens to MiningBlocksManager's signals, never changes the cave

#crack overlay while mining (one png per stage, 32x32, redraw them if you want)
const CRACK_STAGES := [
	"res://scenes/cave/mining/crack/crack_0.png",
	"res://scenes/cave/mining/crack/crack_1.png",
	"res://scenes/cave/mining/crack/crack_2.png",
	"res://scenes/cave/mining/crack/crack_3.png",
	"res://scenes/cave/mining/crack/crack_4.png",
]
const CRACK_SHADER := "res://scenes/cave/mining/crack_mask.gdshader"

@export var manager: MiningBlocksManager
@export var cave: CaveManager

@export var miningParticle: CPUParticles2D
@export var wrongToolMiningParticle: CPUParticles2D
@export var after_break_par: CPUParticles2D
@export var break_sound: AudioStreamPlayer  #sound and pitch come from the ore's OreData

#crack sprite on top of the block being mined (made in _ready)
var crack: Sprite2D
var crack_textures: Array[Texture2D] = []


func _ready() -> void:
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

	manager.aimed.connect(_on_aimed)
	manager.started.connect(_on_started)
	manager.progressed.connect(_on_progressed)
	manager.stopped.connect(_on_stopped)
	manager.broke.connect(_on_broke)


#particles follow the tool tip every frame
func _on_aimed(global_pos: Vector2) -> void:
	miningParticle.global_position = global_pos
	wrongToolMiningParticle.global_position = global_pos


func _on_started(cell: Vector2i, _ore: String, correct_tool: bool) -> void:
	_show_crack(cell)
	#right tool = big sparks, wrong tool = small dust (block won't break)
	#(swapped on purpose: players read the big sparks as "this is working")
	miningParticle.emitting = not correct_tool
	wrongToolMiningParticle.emitting = correct_tool


func _on_progressed(_cell: Vector2i, progress: float) -> void:
	var stage := mini(int(progress * crack_textures.size()), crack_textures.size() - 1)
	crack.texture = crack_textures[stage]


func _on_stopped() -> void:
	crack.hide()
	miningParticle.emitting = false
	wrongToolMiningParticle.emitting = false
	after_break_par.global_position = miningParticle.global_position
	after_break_par.emitting = true


func _on_broke(_cell: Vector2i, ore: String, _global_pos: Vector2) -> void:
	var data := Ores.get_ore(ore)
	if data == null or data.break_sound == null:
		return
	break_sound.stream = data.break_sound
	break_sound.pitch_scale = data.break_pitch * randf_range(0.8, 1.2)
	break_sound.play()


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
