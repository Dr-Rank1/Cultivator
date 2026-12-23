shader_type canvas_item;

uniform float progress = 1.0;
uniform vec4 seal_color : source_color = vec4(0.698, 0.227, 0.184, 1.0);

void fragment() {
	vec2 p = UV - vec2(0.5);
	float box = max(abs(p.x), abs(p.y));
	float ring = smoothstep(0.46, 0.42, box) * (1.0 - smoothstep(0.34, 0.30, box));
	COLOR = vec4(seal_color.rgb, seal_color.a * ring * progress);
}
