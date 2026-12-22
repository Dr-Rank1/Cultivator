shader_type canvas_item;

uniform float progress = 0.0;
uniform vec4 bolt_color : source_color = vec4(0.95, 0.93, 0.86, 1.0);

void fragment() {
	float x = UV.x + 0.08 * sin(UV.y * 18.0 + progress * 6.0);
	float core = smoothstep(0.46, 0.49, x) * (1.0 - smoothstep(0.51, 0.54, x));
	float glow = smoothstep(0.38, 0.50, x) * (1.0 - smoothstep(0.50, 0.62, x));
	float fall = smoothstep(0.0, 0.12, UV.y) * (1.0 - smoothstep(progress, progress + 0.18, UV.y));
	float alpha = (core * 0.95 + glow * 0.35) * fall;
	COLOR = vec4(bolt_color.rgb, bolt_color.a * alpha);
}
