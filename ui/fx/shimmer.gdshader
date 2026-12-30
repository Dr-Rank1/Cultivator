shader_type canvas_item;

void fragment() {
	float band = fract((UV.x + UV.y) * 0.5 - TIME * 0.4);
	float shine = smoothstep(0.0, 0.08, band) * (1.0 - smoothstep(0.08, 0.16, band));
	COLOR.rgb += vec3(0.9, 0.8, 0.5) * shine * 0.6;
}
