shader_type spatial;
// Fensterglas mit leichter Spiegelung und Fresnel.
render_mode blend_mix, cull_disabled, depth_draw_opaque;
uniform vec3 tint : source_color = vec3(0.75, 0.85, 0.9);
uniform float base_alpha = 0.12;
void fragment() {
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = tint;
	ROUGHNESS = 0.05;
	METALLIC = 0.0;
	SPECULAR = 0.9;
	ALPHA = clamp(base_alpha + fres * 0.5, 0.0, 0.8);
}
