shader_type spatial;
// Textura repetida por la luz horneada del suelo. Las juntas de la acera se dibujan sin otra textura.
render_mode unshaded;
uniform sampler2D detalle : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D luz : filter_linear, repeat_disable;
uniform vec3 tinte : source_color = vec3(1.0);
uniform float metros = 4.0;
uniform float junta = 0.0;
varying vec2 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec3 c = texture(detalle, mundo / metros).rgb * tinte;
	if (junta > 0.0) {
		vec2 q = mundo / junta;
		vec2 borde = abs(fract(q - 0.5) - 0.5) / fwidth(q);
		c *= mix(0.55, 1.0, clamp(min(borde.x, borde.y), 0.0, 1.0));
	}
	// hornear_calle.py guardó pow(luz / 2, 1 / 2.2) en un plano de 120 por 17 m con centro en z = 0.25.
	vec3 l = 2.0 * pow(texture(luz, vec2(mundo.x / 120.0 + 0.5, (mundo.y - 0.25) / 17.0 + 0.5)).rgb, vec3(2.2));
	ALBEDO = c * l;
}
