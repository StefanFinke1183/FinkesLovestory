shader_type spatial;
// Hervorhebung interaktiver Objekte (als material_overlay): pulsierender Randschein.
render_mode unshaded, blend_add, cull_back, depth_draw_never;

uniform vec4 glow_color : source_color = vec4(1.0, 0.78, 0.4, 1.0);
uniform float intensity = 0.8;

void fragment() {
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float pulse = 0.75 + 0.25 * sin(TIME * 4.0);
	ALBEDO = glow_color.rgb * fres * intensity * pulse;
	ALPHA = 1.0;
}
