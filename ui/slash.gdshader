shader_type canvas_item;

uniform float progress = 0.0;
uniform vec4 ink_color : source_color = vec4(0.11, 0.10, 0.09, 1.0);

void fragment() {
	float band = smoothstep(progress - 0.10, progress, UV.x);
	band *= 1.0 - smoothstep(progress, progress + 0.06, UV.x);
	float stroke = smoothstep(0.46, 0.49, UV.y) * (1.0 - smoothstep(0.51, 0.54, UV.y));
	COLOR = vec4(ink_color.rgb, ink_color.a * band * stroke);
}
