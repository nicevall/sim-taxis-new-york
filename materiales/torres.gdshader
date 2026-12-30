shader_type spatial;
// Torres del fondo: ventanas en cuadrícula sin textura; de lejos se funden en un color parejo.
render_mode unshaded;
varying vec3 mundo;
varying vec3 normal_mundo;
varying flat float tono;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = NORMAL;
	tono = fract(sin(float(INSTANCE_ID) * 12.9898) * 437.58);
}

void fragment() {
	vec2 q = vec2(abs(normal_mundo.x) > 0.5 ? mundo.z : mundo.x, mundo.y) / vec2(1.9, 3.4);
	vec2 f = fract(q);
	float ancho = max(fwidth(q.x), fwidth(q.y));
	float ventana = step(0.22, f.x) * step(f.x, 0.78) * step(0.25, f.y) * step(f.y, 0.8);
	ventana = mix(ventana, 0.31, smoothstep(0.25, 0.7, ancho)) * step(abs(normal_mundo.y), 0.5);
	vec3 pared = mix(vec3(0.20, 0.105, 0.07), vec3(0.27, 0.22, 0.17), tono);
	// El sol bajo entra desde el oeste: esa cara y la que mira al sur reciben más luz.
	float luz = 0.75 + 0.55 * max(0.0, -normal_mundo.x) + 0.35 * max(0.0, normal_mundo.z);
	ALBEDO = mix(pared * luz, vec3(0.12, 0.15, 0.2), ventana);
}
