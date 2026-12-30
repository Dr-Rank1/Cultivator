shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float wave = 0.0;
uniform vec2 origin = vec2(0.5, 0.4);
uniform float aspect = 1.78;

void fragment() {
	vec2 d = (SCREEN_UV - origin) * vec2(1.0, aspect);
	float r = length(d);
	float band = smoothstep(0.12, 0.0, abs(r - wave * 1.4));
	vec2 push = normalize(d + 0.0001) * band * 0.03 * (1.0 - wave);
	COLOR = texture(screen_tex, SCREEN_UV - push);
}
