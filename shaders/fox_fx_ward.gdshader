shader_type spatial;
// The light that stands on the blood moon's safe circles (FoxFx): a low wall of light on the
// ring, a pillar one sees across the whole court, a sign pointing down, sparks rising; and,
// when the moon falls, a dome over each. All circles in one mesh and one draw.
//   UV2.x  piece: 0 wall, 1 pillar, 2 sign, 3 spark, 4 dome     UV2.y  which circle
//   UV     wall: round 0..1, height 0..1; cards: their corner -1..1; dome: round, up 0..1
//   COLOR  r a random number of the piece
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/fox_fx.gdshaderinc"
uniform vec4 safe[4];
// 0 the warning, 1 the blow (domes up).
uniform float blow = 0.0;
uniform float land = 5.0;
uniform float life = 1.6;
varying vec2 v_uv;
varying vec4 v_a;	// piece, near fade, height in metres, facing
varying float v_seed;

void vertex() {
	int i = int(UV2.y + 0.5);
	vec4 s = safe[i];
	float piece = UV2.x;
	v_uv = UV;
	v_seed = COLOR.r;
	vec3 mid = (MODEL_MATRIX * vec4(s.x, 0.0, s.y, 1.0)).xyz;
	vec3 eye = CAMERA_POSITION_WORLD - mid;
	vec3 side = normalize(vec3(eye.z, 0.0, -eye.x) + vec3(0.0001, 0.0, 0.0));
	float rise = smoothstep(0.0, 0.7, age + blow * 10.0);
	vec3 w = mid;
	float near = 1.0;
	float facing = 1.0;
	float hide = 0.0;
	if (piece < 0.5) {
		vec3 dir = vec3(VERTEX.x, 0.0, VERTEX.z);
		w += dir * s.z * 0.985 + vec3(0.0, 0.1 + UV.y * 3.6 * rise, 0.0);
		hide = blow;
	} else if (piece < 1.5) {
		// Wide at its foot, slim above.
		float wide = mix(2.4, 1.1, smoothstep(0.0, 0.4, UV.y));
		w += side * UV.x * wide + vec3(0.0, UV.y * 52.0 * rise, 0.0);
		near = smoothstep(4.0, 13.0, length(eye.xz));
		hide = blow;
	} else if (piece < 2.5) {
		float bob = 0.35 * sin(age * 4.2);
		vec3 up = normalize(vec3(0.0, 1.0, 0.0));
		w += side * UV.x * 1.5 + up * (5.4 + bob + UV.y * 1.7);
		near = smoothstep(4.0, 9.0, length(eye.xz));
		hide = max(blow, 1.0 - step(0.25, age));
	} else if (piece < 3.5) {
		float t = fract(v_seed * 7.7 + age * mix(0.25, 0.5, fract(v_seed * 3.1)));
		vec3 at = mid + vec3(VERTEX.x * s.z * 0.9, 0.2 + t * 6.5, VERTEX.z * s.z * 0.9);
		float size = 0.17 * sin(t * 3.14159) * smoothstep(1.0, 4.0, distance(at, CAMERA_POSITION_WORLD));
		w = at + (INV_VIEW_MATRIX[0].xyz * UV.x + INV_VIEW_MATRIX[1].xyz * UV.y * 1.8) * size;
	} else {
		float up = smoothstep(0.0, 0.10, age);
		float r = s.z * (1.04 + 0.05 * sin(age * 26.0) * exp(-age * 5.0));
		w += VERTEX * vec3(r, r * 0.92 * up, r);
		near = smoothstep(0.5, 3.5, distance(w, CAMERA_POSITION_WORLD));
		facing = abs(dot(normalize(VERTEX), normalize(CAMERA_POSITION_WORLD - w)));
		hide = 1.0 - blow;
	}
	hide = max(hide, step(s.z, 0.0));
	v_a = vec4(piece, near, w.y - mid.y, facing);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(mix(w, mid, hide), 1.0)).xyz;
}

void fragment() {
	float piece = v_a.x;
	vec3 col = vec3(0.75, 0.94, 1.0);
	float a = 0.0;
	float leave = blow > 0.5 ? 1.0 - smoothstep(life * 0.5, life * 0.95, age) : 1.0 - smoothstep(-0.05, 0.15, age - land);
	if (piece < 0.5) {
		float h = v_uv.y;
		float n = texture(grain, vec2(v_uv.x * 5.0, h * 0.25 - age * 0.35)).r;
		float ray = 0.5 + 0.5 * sin(v_uv.x * FULL * 30.0);
		float d = pow(1.0 - h, 1.6) * (0.55 + 0.6 * n + 0.25 * ray);
		col = mix(vec3(0.25, 0.62, 1.0), vec3(0.90, 0.99, 1.0), smoothstep(0.25, 0.85, d));
		a = clamp(d, 0.0, 1.0) * 0.8;
	} else if (piece < 1.5) {
		float x = abs(v_uv.x);
		float n = texture(grain, vec2(v_uv.x * 0.35, v_uv.y * 1.6 - age * 0.5)).r;
		float core = 1.0 - smoothstep(0.16, 0.40, x);
		float veil = 1.0 - smoothstep(0.35, 1.0, x + (n - 0.5) * 0.3);
		col = mix(vec3(0.26, 0.60, 1.0), vec3(0.96, 1.0, 1.0), max(core, 0.25 * n));
		a = (veil * 0.55 + core * 0.4) * pow(1.0 - v_uv.y, 0.7) * smoothstep(0.0, 0.03, v_uv.y);
	} else if (piece < 2.5) {
		// Two bold arrows pointing down into the light.
		vec2 q = vec2(abs(v_uv.x), v_uv.y);
		float m = 0.0;
		float rim = 0.0;
		for (int i = 0; i < 2; i++) {
			float y = q.y + 0.75 - float(i) * 0.82 - q.x * 0.72;
			float d = min(min(y, 0.52 - y), 0.84 - q.x);
			m = max(m, smoothstep(0.08, 0.11, d));
			rim = max(rim, smoothstep(0.0, 0.03, d));
		}
		col = mix(vec3(0.06, 0.16, 0.55), vec3(0.97, 1.0, 1.0), m);
		a = rim * 0.96;
	} else if (piece < 3.5) {
		float d = 1.0 - abs(v_uv.x) - abs(v_uv.y);
		col = mix(vec3(0.35, 0.72, 1.0), vec3(1.0), smoothstep(0.25, 0.6, d));
		a = smoothstep(0.0, 0.15, d);
	} else {
		float rim = 1.0 - v_a.w;
		float up = v_uv.y;
		// Petals of light meeting at its crown; ripples where the moon beats on it.
		float seg = abs(fract(v_uv.x * 9.0) - 0.5) * 2.0;
		float rib = smoothstep(0.86, 0.97, seg);
		float ring = smoothstep(0.90, 0.98, fract(up * 4.0 - age * 1.2));
		float hit = exp(-age * 4.0);
		float d = pow(rim, 2.2) * 0.85 + rib * 0.35 + ring * 0.25 + hit * (0.25 + 0.4 * up);
		col = mix(vec3(0.22, 0.58, 1.0), vec3(0.97, 1.0, 1.0), smoothstep(0.35, 0.95, d));
		a = clamp(0.16 + d * 0.78, 0.0, 0.95);
	}
	a *= leave * v_a.y;
	if (a < 0.004) discard;
	ALBEDO = col * a;
	ALPHA = a;
}
