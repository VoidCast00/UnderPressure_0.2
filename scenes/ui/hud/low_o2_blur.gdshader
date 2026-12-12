shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float strength : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	//0 in the middle of the screen, 1 at the edges
	float edge = smoothstep(0.15, 0.55, distance(SCREEN_UV, vec2(0.5))) * strength;
	//blurrier toward the edges
	vec3 col = textureLod(screen_tex, SCREEN_UV, edge * 6.0).rgb;
	//darken the edges with a dark red tint
	col = mix(col, vec3(0.25, 0.0, 0.02), edge * 0.9);
	COLOR = vec4(col, 1.0);
}
