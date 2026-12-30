shader_type spatial;
// Flames streaming back from a burning thing along +Z (combat/chatur_ult/_ice_fire.gd): the
// fireball's mantle and long tail, and the flame in the mage's hand. UV.x round it, UV.y 0 at
// the front, 1 at the tail's tip; COLOR.r: 1 the hot inner sheet, 0 the outer one.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float now = 0.0;
uniform float show = 1.0;
uniform float speed = 1.6;
// How much of the front is bare, so the heart shows.
uniform float bare = 1.0;
uniform vec4 smoke : source_color = vec4(0.16, 0.03, 0.03, 1.0);
uniform vec4 ember : source_color = vec4(0.88, 0.12, 0.01, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.44, 0.03, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.90, 0.42, 1.0);
varying float inner;

void vertex() {
	inner = COLOR.r;
	float a = UV.x * TAU;
	float v = UV.y;
	float w = sin(a * 3.0 + v * 14.0 - now * 17.0) * 0.5 + sin(a * 5.0 - v * 23.0 + now * 23.0) * 0.3;
	VERTEX.xy *= 1.0 + w * smoothstep(0.12, 0.7, v) * 0.38;
	VERTEX.xy += vec2(sin(v * 9.0 - now * 9.0), cos(v * 8.0 - now * 7.0)) * v * v * 0.35;
}

void fragment() {
	float v = UV.y;
	vec2 uv = vec2(UV.x * 2.0 + inner * 0.37, v * 1.5 - now * speed);
	float a = texture(grain, uv * vec2(1.0, 0.55)).g;
	float b = texture(grain, uv * vec2(2.0, 1.3) + vec2(0.3, -now * speed * 0.6)).g;
	float n = a * 0.62 + b * 0.38;
	// It thins out towards the tip, in tongues.
	float gate = mix(0.24, 0.72, pow(v, 0.8)) - inner * 0.08;
	float body = smoothstep(gate, gate + 0.13, n);
	float heat = clamp((n - gate) * 2.6 + inner * 0.3 + 0.30 - v * 0.75, 0.0, 1.0);
	vec3 col = mix(smoke.rgb, ember.rgb, smoothstep(0.0, 0.22, heat));
	col = mix(col, hot.rgb, smoothstep(0.22, 0.55, heat));
	col = mix(col, core.rgb, smoothstep(0.62, 1.0, heat));
	float facing = abs(dot(normalize(NORMAL), VIEW));
	float front = 1.0 - smoothstep(0.10, 0.34, v);
	float open = mix(1.0, smoothstep(0.52, 0.12, facing), front * bare);
	ALBEDO = col;
	ALPHA = body * open * mix(0.92, 0.75, v) * smoothstep(1.0, 0.9, v) * show;
}
