shader_type canvas_item;
render_mode blend_add;

uniform vec4 tint : source_color = vec4(0.8, 0.9, 1.0, 1.0);
uniform float power = 1.0;
uniform float seed = 0.0;

float hash(float n) {
	return fract(sin(n * 91.345 + seed) * 47453.5453);
}

float jag(float y, float s) {
	float i = floor(y * s);
	return mix(hash(i), hash(i + 1.0), fract(y * s)) - 0.5;
}

void fragment() {
	float flick = floor(TIME * 9.0);
	float x = 0.5 + jag(UV.y + flick * 0.37, 7.0) * 0.35 + jag(UV.y + flick, 23.0) * 0.08;
	float d = abs(UV.x - x);
	float core = smoothstep(0.012, 0.0, d);
	float halo = exp(-d * 18.0) * 0.6;
	float on = step(0.35, hash(flick * 3.1));
	float fade = 1.0 - smoothstep(0.7, 1.0, UV.y);
	COLOR = vec4(tint.rgb, (core + halo) * on * fade * power);
}
