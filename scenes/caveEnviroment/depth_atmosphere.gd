extends Node

#makes the cave darker and foggier the deeper you are
#reads Global.depthLevel (the player keeps it up to date)

@export var fog: ColorRect
@export var background: ColorRect
@export var darkness: CanvasModulate

@export_category("Depth")
@export var full_depth := 1200.0     #at this depth fog + darkness are at max (slider max 1000 + digging)

@export_category("Fog")
@export var fog_density_top := 0.08    #see-through at the surface
@export var fog_density_bottom := 0.35 #thickest at the bottom
@export var fog_color := Color(0.35, 0.55, 0.6)
@export var fog_darken := 0.5          #how much the fog color darkens at the bottom

@export_category("Background")
@export var background_dark := Color("040b1a")
@export var background_light := Color("0f4066")
@export var background_darken := 0.9

@export_category("Darkness")
@export var ambient_top := Color(0.16, 0.2, 0.26) #a bit of light near the surface
@export var ambient_bottom := Color(0, 0, 0)      #pitch black deep down

func _process(_delta: float) -> void:
	var d := get_depth()

	#fog: thicker and murkier
	fog.material.set_shader_parameter("density", lerpf(fog_density_top, fog_density_bottom, d))
	fog.material.set_shader_parameter("fog_color", fog_color.darkened(d * fog_darken))

	#background: darker
	background.material.set_shader_parameter("color_a", background_dark.darkened(d * background_darken))
	background.material.set_shader_parameter("color_b", background_light.darkened(d * background_darken))

	#everything outside the lights: darker
	darkness.color = ambient_top.lerp(ambient_bottom, d)


#0 = surface, 1 = as deep as it gets
func get_depth() -> float:
	return clampf(Global.depthLevel / full_depth, 0.0, 1.0)
