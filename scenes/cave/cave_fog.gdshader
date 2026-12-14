shader_type canvas_item;
//render_mode unshaded;   // see Step 4

//settings (they show up in the Inspector)
uniform float scale = 0.0025;         // size of the fog clouds (smaller = bigger clouds)
uniform float parallax = 1.3;         // >1 = moves faster than the world = looks close to the camera
uniform vec2 wind = vec2(8.0, 2.0);   // drift speed in pixels per second
uniform vec4 fog_color : source_color = vec4(0.35, 0.55, 0.6, 1.0);
uniform float density : hint_range(0.0, 1.0) = 0.2;  // how see-through (0 = invisible), set by DepthAtmosphere
uniform float steps = 5.0;            // number of alpha levels (pixel-art look)
uniform vec2 camera_pos = vec2(0.0);  // set by the script every frame

varying vec2 world_pos;

//--- same noise functions as cave_background_perlin.gdshader ---
vec2 hash(vec2 p) {
		p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
		return -1.0 + 2.0 * fract(sin(p) * 43758.5453);
}

float noise(vec2 p) {
		vec2 i = floor(p);
		vec2 f = fract(p);
		vec2 u = f * f * (3.0 - 2.0 * f);
		float a = dot(hash(i), f);
		float b = dot(hash(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0));
		float c = dot(hash(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0));
		float d = dot(hash(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0));
		return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
		float v = 0.0;
		float amp = 0.5;
		for (int k = 0; k < 4; k++) {
				v += amp * noise(p);
				p *= 2.0;
				amp *= 0.5;
		}
		return v;
}

void vertex() {
		world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
		vec2 p = (world_pos - camera_pos * (1.0 - parallax) - TIME * wind) * scale;
		float n = fbm(p) * 0.5 + 0.5;     // noise in 0..1
		n = smoothstep(0.35, 0.85, n);    // wider range = softer, bigger clouds with gaps between
		n = floor(n * steps) / steps;     // hard steps instead of a smooth gradient
		COLOR = vec4(fog_color.rgb, n * density);
}
