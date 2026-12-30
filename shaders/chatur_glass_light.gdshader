shader_type spatial;
// The flat light of ผีเสื้อแก้วพันตัว (combat/chatur_ult/_butterfly_stage.gd), one draw each:
//   0 the river's band: a strip laid along the butterflies' way, a silk of their colours
//   1 a ring of leaded glass that runs out over the ground (the shatter's chime); a MultiMesh
//     of quads, INSTANCE_CUSTOM x its delay, y its dice
//   2 glass dust: slivers that sink, sway and twinkle; INSTANCE_CUSTOM x delay, y dice
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "chatur_glass.gdshaderinc"
#include "chatur_glass_river.gdshaderinc"
uniform int mode = 0;
uniform float fade = 1.0;
uniform float gain = 1.0;
// 1, 2: seconds since they were let go, and how long one lasts.
uniform float since = 0.0;
uniform float life = 0.7;
uniform float width = 1.0;
varying vec2 v_uv;
varying float v_k;
varying float v_a;
varying flat float v_seed;

void vertex() {
	v_uv = UV;
	v_seed = INSTANCE_CUSTOM.y;
	v_a = 1.0;
	v_k = 0.0;
	vec3 world;
	vec3 n = vec3(0.0, 1.0, 0.0);
	if (mode == 0) {
		float a = head - UV.y * lag;
		vec3 dir;
		vec3 across;
		vec3 p = river(max(a, 0.0), dir, across);
		float taper = smoothstep(0.0, 0.16, UV.y) * (1.0 - smoothstep(0.55, 1.0, UV.y));
		v_a = smoothstep(-0.05, 0.5, a);
		world = p + across * UV.x * width * (0.2 + 0.8 * taper);
		v_k = a;
		n = cross(across, dir);
	} else if (mode == 1) {
		float t = since - INSTANCE_CUSTOM.x;
		v_k = clamp(t / life, 0.0, 1.0);
		v_a = step(0.0, t);
		world = (MODEL_MATRIX * vec4(VERTEX * v_a, 1.0)).xyz;
	} else {
		float t = since - INSTANCE_CUSTOM.x;
		v_k = clamp(t / life, 0.0, 1.0);
		float s = v_seed * 6.2832;
		vec3 at = MODEL_MATRIX[3].xyz + vec3(sin(t * 1.6 + s) * 0.35, -0.95 * t * (0.6 + v_seed * 0.8), cos(t * 1.3 + s * 2.0) * 0.35);
		mat3 spin = about(normalize(vec3(sin(s * 3.0), 0.6, cos(s * 5.0))), t * (2.0 + 3.0 * v_seed) + s);
		float show = step(0.0, t) * smoothstep(0.0, 0.08, v_k) * (1.0 - smoothstep(0.65, 1.0, v_k)) * smoothstep(0.02, 0.2, at.y);
		world = at + spin * (mat3(MODEL_MATRIX) * VERTEX) * show;
		n = spin * vec3(0.0, 0.0, 1.0);
	}
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}

void fragment() {
	vec3 col;
	float a;
	if (mode == 0) {
		float x = abs(v_uv.x);
		col = mix(palette(hue_at(v_uv.y) + v_uv.x * 0.06), vec3(1.0), 0.12);
		// Threads of light run along it.
		float thread = pow(0.5 + 0.5 * sin(v_uv.x * 9.0 + 2.0 * sin(v_k * 1.7) + age * 2.0), 8.0);
		float run = pow(0.5 + 0.5 * sin(v_k * 5.0 - age * 9.0 + v_uv.x * 2.0), 3.0);
		col = mix(col, mix(col, vec3(1.0), 0.65), thread * (0.35 + 0.65 * run));
		float edge = smoothstep(0.86, 0.93, x) * (1.0 - smoothstep(0.96, 1.0, x));
		col = mix(col, GOLD_PALE, edge * 0.7);
		a = (0.46 * (1.0 - smoothstep(0.6, 1.0, x)) + 0.34 * thread * run + 0.5 * edge) * v_a;
	} else if (mode == 1) {
		vec2 p = v_uv * 2.0 - 1.0;
		float r = length(p);
		float e = 1.0 - pow(1.0 - v_k, 3.0);
		float outer = 0.96 * e;
		float wide = mix(0.26, 0.09, e);
		float t = (r - (outer - wide)) / wide;
		float cell = atan(p.y, p.x) / 6.2832 * 22.0 + v_seed * 7.0;
		float id = floor(cell);
		float f = abs(fract(cell) - 0.5);
		float w = max(fwidth(r) / wide, 0.001);
		float inside = smoothstep(-w, w, t) * (1.0 - smoothstep(1.0 - w, 1.0 + w, t));
		float leaded = max(smoothstep(0.42, 0.45, f), max(1.0 - smoothstep(0.08, 0.12, t), smoothstep(0.88, 0.92, t)));
		col = palette(id * 0.29 + v_seed);
		col = mix(col, vec3(1.0), 0.35 * (1.0 - f * 2.0) + 0.25);
		col = mix(col, GOLD_PALE, leaded * 0.85);
		// The chime behind it: two hair-thin rings.
		float hair = 0.0;
		for (int i = 1; i <= 2; i++) {
			float rr = outer - wide * (1.1 + 0.75 * float(i));
			hair = max(hair, (1.0 - smoothstep(0.0, 0.012 + fwidth(r), abs(r - rr))) * step(0.0, rr) * (0.8 - 0.25 * float(i)));
		}
		col = mix(FROST, col, inside);
		a = max(inside * 0.92, hair) * (1.0 - smoothstep(0.5, 1.0, v_k)) * v_a;
	} else {
		float twinkle = pow(0.5 + 0.5 * sin(since * (7.0 + 6.0 * v_seed) + v_seed * 40.0), 4.0);
		col = mix(palette(v_seed * 3.7), vec3(1.0), 0.3 + 0.7 * twinkle);
		a = 0.9;
	}
	a *= fade * gain;
	if (a < 0.008) {
		discard;
	}
	ALBEDO = col;
	ALPHA = clamp(a, 0.0, 1.0);
}
