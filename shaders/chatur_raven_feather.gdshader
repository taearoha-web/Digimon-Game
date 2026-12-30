shader_type spatial;
// Loose raven feathers (combat/chatur_ult/_raven_fx.gd): one swarm, each thrown along its own
// way, then swinging down like a real feather and lying on the ground till it burns away.
// INSTANCE_CUSTOM: x its delay, y its seed, z its size, w how hard it is thrown.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform vec4 c_black : source_color = vec4(0.06, 0.04, 0.1, 1.0);
uniform vec4 c_edge : source_color = vec4(0.66, 0.42, 1.0, 1.0);
uniform vec4 c_fire : source_color = vec4(0.6, 0.28, 1.0, 1.0);
uniform float age = 0.0;
uniform float life = 2.0;
uniform float sink = 1.5;
uniform float ground = 0.06;
varying float v_t;
varying float v_seed;
varying vec3 v_n;

mat3 turn(vec3 a, float g) {
	float c = cos(g);
	float s = sin(g);
	float o = 1.0 - c;
	return mat3(vec3(o * a.x * a.x + c, o * a.x * a.y + a.z * s, o * a.z * a.x - a.y * s),
		vec3(o * a.x * a.y - a.z * s, o * a.y * a.y + c, o * a.y * a.z + a.x * s),
		vec3(o * a.z * a.x + a.y * s, o * a.y * a.z - a.x * s, o * a.z * a.z + c));
}

void vertex() {
	float t = age - INSTANCE_CUSTOM.x;
	v_seed = INSTANCE_CUSTOM.y;
	v_t = t / life;
	float on = step(0.0, t) * step(t, life);
	vec3 at = MODEL_MATRIX[3].xyz + normalize(MODEL_MATRIX[1].xyz) * INSTANCE_CUSTOM.w * (1.0 - exp(-t * 3.2)) / 3.2;
	float swing = sin(t * 3.4 + v_seed * 20.0);
	float loose = smoothstep(0.1, 0.7, t);
	at += vec3(cos(v_seed * 31.0), 0.0, sin(v_seed * 31.0)) * swing * 0.35 * loose;
	at.y -= sink * max(t - 0.12, 0.0) * (0.75 + 0.5 * v_seed) + 0.12 * abs(swing) * loose;
	float lie = 1.0 - smoothstep(0.0, 0.35, at.y - ground);
	at.y = max(at.y, ground + v_seed * 0.02);
	vec3 axis = normalize(vec3(sin(v_seed * 50.0), 0.6, cos(v_seed * 70.0)));
	mat3 r = turn(axis, v_seed * 40.0 + t * (5.0 + 5.0 * v_seed) * (1.0 - lie) * exp(-t * 0.6));
	vec3 p = r * (VERTEX * INSTANCE_CUSTOM.z * on);
	p = mix(p, vec3(p.x, p.y * 0.12, p.z), lie);
	vec3 n = r * NORMAL;
	v_n = n;
	VERTEX = (VIEW_MATRIX * vec4(at + p, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(n, 0.0)).xyz;
}

void fragment() {
	float across = abs(UV.x - 0.5) * 2.0;
	float lit = abs(dot(normalize(v_n), normalize(vec3(-0.45, 0.8, 0.35))));
	vec3 col = c_black.rgb * (0.8 + 0.8 * lit) + c_edge.rgb * 0.16 * pow(lit, 4.0);
	float edge = max(smoothstep(0.72, 0.95, across) * smoothstep(0.1, 0.5, UV.y), smoothstep(0.88, 0.98, UV.y));
	float shaft = 1.0 - smoothstep(0.04, 0.12, across);
	col = mix(col, c_edge.rgb, edge * 0.8 + shaft * 0.3);
	// It burns away from the tip down.
	float burn = smoothstep(0.62, 1.0, v_t);
	float n = fract(sin(dot(floor(UV * vec2(5.0, 14.0)), vec2(12.9, 78.2)) + v_seed * 9.0) * 43758.5);
	float left = 1.0 - UV.y * 0.6 - n * 0.4 - (burn * 1.3 - 0.25);
	if (left < 0.0) {
		discard;
	}
	col = mix(col, c_fire.rgb * 1.2, (1.0 - smoothstep(0.0, 0.2, left)) * step(0.001, burn));
	ALBEDO = col;
}
