shader_type canvas_item;

uniform float level = 0.5;
uniform float bubbles = 0.0;
uniform float motion = 1.0;
uniform vec4 deep : source_color = vec4(0.18, 0.48, 0.41, 1.0);
uniform vec4 bright : source_color = vec4(0.31, 0.71, 0.6, 1.0);

float hash(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void fragment() {
	vec2 p = UV - 0.5;
	float r = length(p);
	float mask = smoothstep(0.5, 0.49, r);
	float t = TIME * motion;
	float top = 1.0 - level;
	float amp = 0.025 * (1.0 - step(0.999, level)) + bubbles * 0.02;
	float front = top + sin(UV.x * 7.0 + t * 2.2) * amp;
	float back = top + sin(UV.x * 5.0 - t * 1.6 + 1.3) * amp * 1.2;
	float in_front = smoothstep(front, front + 0.01, UV.y);
	float in_back = smoothstep(back, back + 0.01, UV.y);
	vec3 col = mix(bright.rgb, deep.rgb, smoothstep(front, 1.1, UV.y));
	col += vec3(0.1, 0.25, 0.2) * smoothstep(0.035, 0.0, abs(UV.y - front - 0.01));
	for (int i = 0; i < 8; i++) {
		float f = float(i);
		vec2 b = vec2(0.2 + 0.6 * hash(f + 1.0), 1.0 - fract(t * (0.3 + 0.3 * hash(f)) + hash(f + 7.0)));
		float size = 0.015 + 0.02 * hash(f + 3.0);
		float ring = smoothstep(size, size * 0.6, length(UV - b));
		col += vec3(ring) * (0.12 + bubbles * 0.6) * in_front;
	}
	col *= 1.0 - smoothstep(0.3, 0.5, r) * 0.35;
	float gloss = smoothstep(0.2, 0.0, length((p - vec2(-0.18, -0.24)) * vec2(1.0, 1.8)));
	vec3 out_col = mix(deep.rgb * 0.8, col, in_front);
	float a = max(in_front, in_back * 0.6);
	COLOR = vec4(mix(out_col, vec3(1.0), gloss * 0.25), max(a, gloss * 0.25) * mask);
}
