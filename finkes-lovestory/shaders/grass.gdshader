shader_type spatial;
// Gras-Büschel für MultiMesh: Farbverlauf Wurzel→Spitze, Wind, beidseitig.
render_mode cull_disabled, diffuse_burley;

uniform vec3 root_color : source_color = vec3(0.16, 0.26, 0.08);
uniform vec3 tip_color : source_color = vec3(0.55, 0.66, 0.24);
uniform float wind_strength = 0.12;

varying float hgt;
varying vec3 wpos;

void vertex() {
	hgt = UV.y;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wpos = wp;
	float w = sin(TIME * 1.7 + wp.x * 0.6 + wp.z * 0.4) + 0.5 * sin(TIME * 3.1 + wp.z * 1.3);
	float bend = (1.0 - UV.y);
	VERTEX.x += w * wind_strength * bend * bend;
	VERTEX.z += w * wind_strength * 0.5 * bend * bend;
}

void fragment() {
	float t = 1.0 - hgt;
	float v = fract(sin(dot(floor(wpos.xz * 3.0), vec2(12.9898, 78.233))) * 43758.5453);
	ALBEDO = mix(root_color, tip_color * (0.85 + v * 0.3), t);
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	BACKLIGHT = tip_color * 0.5 * t;
	AO = mix(0.5, 1.0, t);
}
