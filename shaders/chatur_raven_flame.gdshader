shader_type spatial;
// Tongues of black fire (combat/chatur_ult/_raven_fx.gd, flames): one swarm of cards that
// stand upright and turn to the camera; black hearts, violet lips. INSTANCE_CUSTOM: x its
// delay, y its seed, z its size, w how far it is thrown out along the card's own X.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform vec4 c_black : source_color = vec4(0.05, 0.02, 0.09, 1.0);
uniform vec4 c_fire : source_color = vec4(0.55, 0.22, 1.0, 1.0);
uniform vec4 c_pale : source_color = vec4(0.93, 0.84, 1.0, 1.0);
uniform float age = 0.0;
uniform float life = 1.0;
uniform float rise = 0.6;
varying float v_t;
varying float v_seed;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	float t = age - INSTANCE_CUSTOM.x;
	v_seed = INSTANCE_CUSTOM.y * 40.0;
	v_t = t / life;
	float on = step(0.0, t) * step(t, life);
	float go = 1.0 - exp(-max(t, 0.0) * 4.5);
	vec3 at = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz + normalize(MODEL_MATRIX[0].xyz) * INSTANCE_CUSTOM.w * go + vec3(0.0, rise * max(t, 0.0), 0.0);
	float size = INSTANCE_CUSTOM.z * (0.45 + 0.75 * go) * on;
	// Upright, but leaning back enough to stand full in a camera that looks down.
	vec3 right = vec3(VIEW_MATRIX[0][0], VIEW_MATRIX[1][0], VIEW_MATRIX[2][0]);
	vec3 up = normalize(vec3(VIEW_MATRIX[0][1], VIEW_MATRIX[1][1], VIEW_MATRIX[2][1]) + vec3(0.0, 0.8, 0.0));
	VERTEX = (VIEW_MATRIX * vec4(at + (right * VERTEX.x * 0.72 + up * (VERTEX.y + 0.72) * 1.1) * size, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec2 p = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	float t = age * 1.0;
	float bend = (noise(vec2(p.y * 1.6 - t * 1.9, v_seed)) - 0.5) * 0.9 * p.y;
	float x = abs(p.x + bend);
	float wide = 0.95 * sin(min(pow(p.y + 0.03, 0.62), 1.0) * 3.0) * (1.0 - 0.35 * p.y);
	float lick = noise(vec2(p.x * 3.2 + v_seed, p.y * 2.6 - t * 3.4)) * 0.6 + noise(vec2(p.x * 7.0 + v_seed, p.y * 5.0 - t * 5.6)) * 0.4;
	float body = (wide - x) + (lick - 0.55) * (0.55 + 0.7 * p.y) - smoothstep(0.3, 1.0, v_t) * (0.75 + p.y * 1.3);
	float lip = 1.0 - smoothstep(0.04, 0.36, body);
	vec3 col = mix(c_black.rgb, c_fire.rgb, lip * 0.95);
	col = mix(col, c_pale.rgb, pow(lip, 4.0) * 0.45);
	col += c_fire.rgb * smoothstep(0.6, 0.9, lick) * 0.25 * (1.0 - lip);
	float al = smoothstep(0.0, 0.12, body) * mix(0.93, 0.97, lip) * (1.0 - smoothstep(0.85, 1.0, v_t));
	if (al < 0.01) {
		discard;
	}
	ALBEDO = col;
	ALPHA = al;
}
