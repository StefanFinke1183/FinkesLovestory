shader_type spatial;
// Prozedurale rote Backsteinwand (Weltkoordinaten, keine Textur nötig).
uniform vec3 brick_a : source_color = vec3(0.55, 0.18, 0.12);
uniform vec3 brick_b : source_color = vec3(0.68, 0.26, 0.16);
uniform vec3 mortar : source_color = vec3(0.72, 0.68, 0.62);
uniform vec2 brick_size = vec2(0.24, 0.075);
uniform float mortar_w = 0.012;

varying vec3 wp;
varying vec3 wn;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 uv = abs(wn.x) > 0.5 ? wp.zy : wp.xy;
	if (abs(wn.y) > 0.5) { uv = wp.xz; }
	vec2 cell = uv / brick_size;
	float row = floor(cell.y);
	cell.x += mod(row, 2.0) * 0.5;
	vec2 id = floor(cell);
	vec2 f = fract(cell);
	vec2 mw = vec2(mortar_w / brick_size.x, mortar_w / brick_size.y);
	float m = step(mw.x, f.x) * step(f.x, 1.0 - mw.x) * step(mw.y, f.y) * step(f.y, 1.0 - mw.y);
	float h = hash(id);
	vec3 bc = mix(brick_a, brick_b, h) * (0.85 + 0.25 * hash(id + 3.7));
	ALBEDO = mix(mortar, bc, m);
	ROUGHNESS = mix(0.95, 0.8, m);
	NORMAL_MAP = vec3(0.5, 0.5, 1.0) + vec3((1.0 - m) * 0.0, (1.0 - m) * -0.15, 0.0);
}
