class_name Player
extends CharacterBody2D



#movement==================================================
@export var speed: float = 150
@export var friction: float = 0.4
@export var acceleration: float = 0.1
@export var rotation_speed: float = 4


#nodes ===============================================================
@export var light: PointLight2D
@export var BubblesParticles: CPUParticles2D
var glowStickScene:PackedScene = preload("res://scenes/items/glowStick/glow_stick.tscn")

@export var glow_sticks: Node2D
@onready var flashlight: Node2D = $Flashlight  #only on after buying it in the shop (Items & Tools)

#tool pose================================================
#holding left click: torso shows "mining" (hands forward, last frame of Scuba_Diver_Torso.png) and the tool shows
#otherwise: tool hidden, normal swimming
const MINING_ANIM := &"mining"
const SWIM_ANIM := &"swiming"
@onready var body: AnimatedSprite2D = $body
@onready var tool_holders: Array[Node2D] = [$Tool, $SpawnPoints]  #equipped tools are spawned in here
var using_tool := false

#depth================================================
const TILE_SIZE := 32.0
var start_y := 0.0
var start_depth := 0  #what the anchor slider was set to


func _ready() -> void:
	Global.player = self
	flashlight.visible = Upgrades.owns_item("Flashlight")
	start_y = global_position.y
	start_depth = Global.depthLevel
	for holder in tool_holders:
		holder.visible = false


func _physics_process(delta: float) -> void:
	move(delta)
	update_depth_level()


#slider depth + how far below the start we are (going up lowers it, never below 0)
func update_depth_level() -> void:
	var tiles_down := (global_position.y - start_y) / TILE_SIZE
	Global.depthLevel = maxi(start_depth + roundi(tiles_down * Global.meters_per_tile), 0)


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("throw"):
		throwGlowstick()
	Inventory.oxygen -= delta
	update_tool_pose()


#only does something when you start or stop holding click
func update_tool_pose() -> void:
	var mining := is_clicking()
	if mining == using_tool:
		return
	using_tool = mining

	for holder in tool_holders:
		holder.visible = mining
	body.play(MINING_ANIM if mining else SWIM_ANIM)

	


#input===================================================================
func get_movement_input() -> Vector2:
	return Input.get_vector("left", "right", "up", "down")


func is_clicking() -> bool:
	return Input.is_action_pressed("mouseClickLeft")


#move=======================================================================
func move(delta: float) -> void:
	var direction := get_movement_input()

	if direction != Vector2.ZERO:
		velocity = velocity.lerp(direction * speed * Upgrades.move_speed(), acceleration)
		rotation = lerp_angle(rotation, direction.angle() + PI / 2, rotation_speed * delta)
		light.global_rotation = 0.0
	else:
		velocity = velocity.lerp(Vector2.ZERO, friction)
	if is_clicking():
		rotation = lerp_angle(rotation, global_position.angle_to_point(get_global_mouse_position()) + PI * 0.5, (rotation_speed * delta) )
	move_and_slide()


#mine=======================================================================

func throwGlowstick() -> void:
	var glowStick: RigidBody2D = glowStickScene.instantiate()
	glow_sticks.add_child(glowStick)
	glowStick.global_position = global_position
	var dir := (get_global_mouse_position() - global_position).normalized()
	glowStick.rotation = global_position.angle_to_point(get_global_mouse_position())
	glowStick.linear_velocity = dir * 100.0
	


func _on_timer_timeout() -> void:
	BubblesParticles.emitting = true
