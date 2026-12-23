shader_type canvas_item;

uniform float drift = 0.0;
uniform float quality = 1.0;
uniform vec4 mist_color : source_color = vec4(0.788, 0.816, 0.784, 0.35);

void fragment() {
	float wave = sin((UV.x + drift) * 8.0) * 0.5 + 0.5;
	float band = smoothstep(0.15, 0.85, UV.y) * wave * quality;
	COLOR = vec4(mist_color.rgb, mist_color.a * band);
}
