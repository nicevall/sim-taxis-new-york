shader_type spatial;
// Sombra de contacto del taxi: una mancha suave, sin mapa de sombras.
render_mode unshaded, blend_mix, depth_draw_never;

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float d = length(max(p - vec2(0.62, 0.35), 0.0) / vec2(0.38, 0.65));
	ALBEDO = vec3(0.0);
	ALPHA = 0.78 * smoothstep(1.0, 0.0, d);
}
