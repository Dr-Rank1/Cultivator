shader_type canvas_item;

uniform float progress = 0.0;
uniform float quality = 1.0;

void fragment() {
	float edge = progress * quality;
	float mask = smoothstep(edge - 0.08, edge + 0.02, UV.x + UV.y * 0.15);
	COLOR.a *= mask;
}
