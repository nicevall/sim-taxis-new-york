shader_type spatial;
// Color y luz ya vienen en la textura: no se calcula ninguna luz en tiempo real.
render_mode unshaded;
uniform sampler2D horneado : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 tinte : source_color = vec3(1.0);

void fragment() {
	ALBEDO = texture(horneado, UV).rgb * tinte;
}
