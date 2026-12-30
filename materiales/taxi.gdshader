shader_type spatial;
// Un solo material para todo el taxi: el color va en el vértice y la aspereza en su canal alfa.
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = COLOR.a;
	SPECULAR = 0.6;
}
