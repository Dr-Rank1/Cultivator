shader_type canvas_item;

uniform float strength = 0.08;
uniform float quality = 1.0;

void fragment() {
	vec2 uv = UV * vec2(1080.0, 1920.0);
	float n = fract(sin(dot(uv, vec2(12.9898, 78.233))) * 43758.5453);
	float grain = (n - 0.5) * strength * quality;
	COLOR = vec4(0.11, 0.10, 0.09, abs(grain) * 1.6);
}
