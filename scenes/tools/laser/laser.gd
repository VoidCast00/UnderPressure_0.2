extends Node2D

var mining:bool = false
var is_lasering := false


@export var LaserSound: AudioStreamPlayer
@export var laserLine: Line2D
@export var ray_cast: RayCast2D

const WRONG_TOOL_MUFFLE_HZ := 6000.0  #wrong tool: sound above this is cut (laser sound is high (around 8000 Hz))

const LASER_LENGTH := 200.0
const CELL_HIT_RANGE := 60.0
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
	var hit = get_laser_hit()

	#not mining
	if hit == null:
		if is_lasering:
			is_lasering = false
			laserLine.hide()
			LaserSound.stop()
			Global.mining_manager.stopMining()
		return

	#laser
	is_lasering = true
	show_laser(hit)
	if not LaserSound.playing:
		LaserSound.play()

	Global.mining_manager.startMining(hit - ray_cast.get_collision_normal() )
	Global.mining_manager.apply_tool_sound(LaserSound, WRONG_TOOL_MUFFLE_HZ)  #muffled when it's the wrong tool


#returns hit point on the cave, or null
func get_laser_hit():
	if not Global.cave_tilemap or not is_clicking():
		return null
		

	#aim at mouse, max laser length
	var from := global_position
	var dir := get_global_mouse_position() - from
	dir = dir.limit_length(LASER_LENGTH)

	#raycast
	ray_cast.global_position = from
	ray_cast.target_position = ray_cast.to_local(from + dir)
	ray_cast.force_raycast_update()

	#only the cave counts
	if not ray_cast.is_colliding() or ray_cast.get_collider() != Global.cave_tilemap:
		return null

	return ray_cast.get_collision_point()


#laser
func show_laser(target: Vector2) -> void:
	laserLine.show()
	laserLine.points = PackedVector2Array([
		laserLine.to_local($Marker2D.global_position),
		laserLine.to_local(target)
	])
