extends Node2D

var mining:bool = false
var is_Drilling := false


@export var drillSound: AudioStreamPlayer
@export var ray_cast: RayCast2D

const WRONG_TOOL_MUFFLE_HZ := 400.0  #wrong tool: sound above this is cut (drill sound is a low hum + grinding on top)


var mining_pos:Vector2
var mining_pos_last_frame:Vector2
var mining_state:bool = false
var mining_state_last_frame:bool = false



func is_clicking() -> bool:
	return Input.is_action_pressed("mouseClickLeft")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	mine(delta)



func mine(_delta: float) -> void:
	var hit = get_drill_hit()

	#not mining
	if hit == null:
		if is_Drilling:
			is_Drilling = false
			drillSound.stop()
			Global.mining_manager.stopMining()
		return

	is_Drilling = true
	if not drillSound.playing:
		drillSound.play()

	Global.mining_manager.startMining(hit - ray_cast.get_collision_normal() )
	Global.mining_manager.apply_tool_sound(drillSound, WRONG_TOOL_MUFFLE_HZ)  #muffled when it's the wrong tool


func get_drill_hit():
	if not Global.cave_tilemap or not is_clicking():
		return null
	
	if not ray_cast.is_colliding() or ray_cast.get_collider() != Global.cave_tilemap:
		return null

	return ray_cast.get_collision_point()
