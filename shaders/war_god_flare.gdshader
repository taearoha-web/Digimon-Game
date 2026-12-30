shader_type spatial;
// The elements burning round the war god's four spear heads (_war_god_body.gd flare_mesh):
// cards along each head, UV.x -1..1 across, UV.y 0..1 from its foot past its point, and one
// flare turned to the camera at its heart. UV2.x: 0 fire, 1 frost, 2 lightning, 3 light,
// 4 the flare (UV2.y: whose). Alpha blended: it keeps its colour in full daylight.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/war_god_pose.gdshaderinc"
uniform vec4 kindle = vec4(1.0);
uniform float fade = 1.0;
varying vec2 v_what;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_what = UV2;
	int code = int(CUSTOM0.x + 0.5);
	int a = (code - (code / 32) * 32) * 4;
	vec3 p = mat3(bones[a], bones[a + 1], bones[a + 2]) * VERTEX + bones[a + 3];
	if (UV2.x > 3.5) {
		float on = kindle[int(UV2.y + 0.5)];
		vec3 at = (MODELVIEW_MATRIX * vec4(p, 1.0)).xyz;
		float s = length(MODEL_MATRIX[0].xyz) * (0.95 + 0.75 * max(on - 1.0, 0.0)) * min(on, 1.0);
		at.xy += UV * s;
		at.z += 0.3;
		POSITION = PROJECTION_MATRIX * vec4(at, 1.0);
	} else {
		VERTEX = p;
	}
}

void fragment() {
	int kind = int(v_what.x + 0.5);
	vec3 col;
	float al;
	float x = abs(UV.x);
	float y = UV.y;
	if (kind == 4) {
		int who = int(v_what.y + 0.5);
		vec3 tint = who == 0 ? vec3(1.0, 0.32, 0.03) : (who == 1 ? vec3(0.3, 0.8, 1.0) : (who == 2 ? vec3(0.48, 0.2, 1.0) : vec3(1.0, 0.76, 0.24)));
		float r = length(UV);
		float halo = pow(max(1.0 - r, 0.0), 2.2) * 0.5;
		col = mix(tint, vec3(1.0, 0.98, 0.92), smoothstep(0.75, 0.1, r) * 0.25);
		al = halo * min(kindle[who], 1.0);
	} else if (kind == 0) {
		// Tongues of flame streaming to the point.
		float n = noise(vec2(UV.x * 2.4 + v_what.y * 7.0, y * 3.2 - age * 3.4)) * 0.62 + noise(vec2(UV.x * 5.5 - v_what.y * 3.0, y * 7.0 - age * 6.2)) * 0.38;
		float body = n * 1.25 + 0.5 - x * (0.95 + y * 0.9) - pow(y, 2.2) * 0.75 - smoothstep(0.12, 0.0, y) * 0.8;
		al = smoothstep(0.08, 0.2, body);
		float h = clamp(body * 1.7, 0.0, 1.0);
		col = mix(vec3(0.86, 0.06, 0.0), vec3(1.0, 0.36, 0.02), smoothstep(0.1, 0.4, h));
		col = mix(col, vec3(1.0, 0.78, 0.16), smoothstep(0.45, 0.8, h));
		al *= 0.94 * kindle.x;
	} else if (kind == 1) {
		// Cold mist rolling off it, points of frost.
		float n = noise(vec2(UV.x * 2.0 + v_what.y * 5.0, y * 3.0 + age * 0.8)) * 0.6 + noise(vec2(UV.x * 5.0, y * 7.0 + age * 1.5 + v_what.y)) * 0.4;
		al = smoothstep(0.4, 0.9, n + 0.35 - x * 0.9) * sin(clamp(y, 0.0, 1.0) * 3.14159) * 0.6;
		vec2 g = vec2(UV.x * 4.0 + v_what.y, y * 6.0 + age * 0.5);
		vec2 c = fract(g) - 0.5;
		float spark = step(0.72, hash(floor(g))) * max(0.0, 1.0 - (abs(c.x) + abs(c.y)) * 3.6) * (0.5 + 0.5 * sin(age * 7.0 + hash(floor(g)) * 30.0));
		al = max(al, spark * step(x, 0.9)) * min(kindle.y, 1.3);
		col = mix(vec3(0.55, 0.88, 1.0), vec3(1.0), spark);
	} else if (kind == 2) {
		// Arcs crawling up the head, a new one ten times a second.
		float beat = floor(age * 11.0 + v_what.y * 0.37);
		al = 0.0;
		float core = 0.0;
		for (int i = 0; i < 2; i++) {
			float fi = float(i);
			float seg = y * 7.0;
			float i0 = floor(seg);
			float way = mix(hash(vec2(i0, beat + fi * 13.0 + v_what.y)), hash(vec2(i0 + 1.0, beat + fi * 13.0 + v_what.y)), fract(seg)) * 2.0 - 1.0;
			float d = abs(UV.x - way * 0.8 * sin(y * 3.14159));
			al = max(al, smoothstep(0.17, 0.03, d));
			core = max(core, smoothstep(0.06, 0.02, d));
		}
		float on = step(0.3, hash(vec2(beat, v_what.y * 3.0 + 1.0)));
		al *= on * smoothstep(0.0, 0.08, y) * smoothstep(1.0, 0.9, y) * min(kindle.z, 1.4) * 0.9;
		col = mix(vec3(0.42, 0.14, 1.0), vec3(1.0, 0.96, 1.0), core);
	} else {
		// Long rays fanning from the ring, slowly turning over.
		float ray = pow(0.5 + 0.5 * sin(UV.x * 9.0 + v_what.y * 2.0 + sin(age * 0.9) * 1.6), 4.0);
		al = ray * (1.0 - x) * smoothstep(0.02, 0.3, y) * smoothstep(1.0, 0.55, y) * 0.55 * min(kindle.w, 1.4);
		col = mix(vec3(1.0, 0.72, 0.2), vec3(1.0, 0.96, 0.75), ray);
	}
	al *= fade;
	if (al < 0.01) {
		discard;
	}
	ALBEDO = col;
	ALPHA = clamp(al, 0.0, 1.0);
}
