extends Node2D

var mining:bool = false
var is_Cutting := false


@export var cuttingSound: AudioStreamPlayer
@export var ray_cast: RayCast2D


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
	var hit = get_cutter_hit()

	#not mining
	if hit == null:
		if is_Cutting:
			is_Cutting = false
			cuttingSound.stop()
			Global.mining_manager.stopMining()
		return

	is_Cutting = true
	if not cuttingSound.playing:
		cuttingSound.play()

	Global.mining_manager.startMining(hit - ray_cast.get_collision_normal() )


func get_cutter_hit():
	if not Global.cave_tilemap or not is_clicking():
		return null
	
	if not ray_cast.is_colliding() or ray_cast.get_collider() != Global.cave_tilemap:
		return null

	return ray_cast.get_collision_point()
