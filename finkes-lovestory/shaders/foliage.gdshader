shader_type spatial;
// Stilisiertes Laub: Wind-Bewegung, Farbvariation je Instanz/Weltposition, Durchleuchtung (Backlight).
render_mode cull_back, diffuse_burley;

uniform vec3 color_a : source_color = vec3(0.22, 0.38, 0.14);
uniform vec3 color_b : source_color = vec3(0.45, 0.58, 0.20);
uniform vec3 backlight_color : source_color = vec3(0.55, 0.65, 0.18);
uniform float wind_strength = 0.06;
uniform float wind_speed = 1.2;
uniform sampler2D noise_tex : hint_default_white, repeat_enable;

varying vec3 world_pos;
varying float variation;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = clamp(VERTEX.y + 0.5, 0.0, 1.5);
	float w = sin(TIME * wind_speed + wp.x * 0.35 + wp.z * 0.27) * 0.6 + sin(TIME * wind_speed * 2.3 + wp.z * 0.9) * 0.4;
	VERTEX.x += w * wind_strength * h;
	VERTEX.z += w * wind_strength * 0.6 * h;
	world_pos = wp;
	variation = fract(sin(dot(MODEL_MATRIX[3].xyz, vec3(12.9898, 78.233, 45.164))) * 43758.5453);
}

void fragment() {
	float n = texture(noise_tex, world_pos.xz * 0.35 + world_pos.y * 0.2).r;
	vec3 base = mix(color_a, color_b, clamp(n * 0.8 + variation * 0.45 - 0.15, 0.0, 1.0));
	// dunklere Unterseiten wirken wie Selbstverschattung im Laub
	float up = clamp(NORMAL.y * 0.5 + 0.5, 0.0, 1.0);
	ALBEDO = base * mix(0.7, 1.08, up);
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
	BACKLIGHT = backlight_color * 0.6;
}
