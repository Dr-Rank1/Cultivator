shader_type canvas_item;

uniform sampler2D mask;
uniform vec4 ink : source_color = vec4(0.06, 0.08, 0.08, 1.0);
uniform float progress = 0.0;

void fragment() {
	float m = texture(mask, UV).r;
	float edge = progress * 1.3 - 0.15;
	COLOR = vec4(ink.rgb, smoothstep(edge - 0.15, edge + 0.15, m));
}
