shader_type spatial;
// The painted pieces of the nine-tailed fox's blows (combat/fox_fx/_kit.gd, class Paint): torn
// ground, crescents of claw light, flames, fire curtains, rings, petals, shafts of blood light
// and the tail of fire. One mesh and one draw a blow; every piece carries its own delay, life
// and motion and moves here from `age` alone.
//   VERTEX   the piece's place (metres)    UV  its own coordinates    UV2  delay, life
//   COLOR.a  its strength
//   CUSTOM0  speed, w the air's drag       CUSTOM1  its sizes (by kind)
//   CUSTOM2  x kind, y tone (fox_ramp), z seed, w fall
//   kind 0 torn ground   UV -1..1, CUSTOM1.x metres of its radius
//        1 crack         UV.x across -1..1, UV.y metres from its start; CUSTOM1.x metres a second
//        2 ring          VERTEX direction, CUSTOM0 middle, CUSTOM1 from, to, band
//        3 crescent      UV.x along the stroke 0..1, UV.y 0 foot .. 1 edge; CUSTOM1.x sweep seconds,
//                        y how long its tail stays
//        4 flame         UV.x -1..1, UV.y 0..1; CUSTOM1 width, height, lean x, lean z
//        5 petal         UV corner; CUSTOM1 size, 0, turn, roll
//        6 fire curtain  UV.x metres along it, UV.y 0..1; CUSTOM1.x height, y metres it runs out
//                        (along CUSTOM0.xz), z how far it leans with it
//        7 tail of fire  UV.x -1..1, UV.y 0..1 along; CUSTOM1 length, width
//        8 shaft         UV.x -1..1, UV.y 0..1; CUSTOM1 width, height
//        9 flash         UV corner; CUSTOM1 size from, to
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/fox_fx.gdshaderinc"
// The moon's safe circles (x, z, radius): nothing falls on them.
uniform vec4 safe[4];
uniform float tail_tip = 1.0;
varying vec2 v_uv;
varying vec4 v_a;	// kind, share of its life, tone, seed
varying vec4 v_b;	// seconds, near fade, own, own
varying float v_power;

void vertex() {
	float t = age - UV2.x;
	float p = t / max(UV2.y, 0.01);
	float ht = max(t, 0.0);
	float kind = CUSTOM2.x;
	float unit = length(MODEL_MATRIX[1].xyz);
	float live = step(0.0, t) * step(p, 1.0);
	float drag = max(CUSTOM0.w, 0.01);
	float flown = (1.0 - exp(-drag * ht)) / drag;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	vec3 at = VERTEX;
	vec3 w;
	float near = 1.0;
	v_uv = UV;
	v_b = vec4(t, 1.0, CUSTOM1.x, CUSTOM1.y);
	if (kind < 1.5 || (kind > 2.5 && kind < 3.5)) {
		w = (MODEL_MATRIX * vec4(at, 1.0)).xyz;
		if (kind > 2.5) {
			near = smoothstep(1.5, 5.0, distance(w, CAMERA_POSITION_WORLD));
		}
	} else if (kind < 2.5) {
		float r = mix(CUSTOM1.x, CUSTOM1.y, 1.0 - pow(1.0 - clamp(p, 0.0, 1.0), 2.4));
		float band = min(r, CUSTOM1.z * (1.0 - 0.4 * clamp(p, 0.0, 1.0)));
		w = (MODEL_MATRIX * vec4(CUSTOM0.xyz + vec3(at.x, 0.0, at.z) * (r - (1.0 - UV.y) * band) + vec3(0.0, at.y, 0.0), 1.0)).xyz;
	} else if (kind < 4.5) {
		at += CUSTOM0.xyz * flown;
		w = (MODEL_MATRIX * vec4(at, 1.0)).xyz;
		vec3 axis = normalize(mat3(MODEL_MATRIX) * vec3(CUSTOM1.z, 1.0, CUSTOM1.w));
		vec3 eye = CAMERA_POSITION_WORLD - w;
		vec3 side = normalize(cross(axis, eye) + vec3(0.0001, 0.0, 0.0));
		float pop = clamp(t / 0.12, 0.0, 1.0);
		float grow = pop * (1.0 + 0.35 * sin(pop * 3.14159)) * (1.0 - 0.35 * smoothstep(0.4, 1.0, p));
		near = smoothstep(1.5, 1.5 + CUSTOM1.x * 1.6 + 2.0, length(eye));
		w += (side * UV.x * CUSTOM1.x * mix(0.7, 1.0, pop) + axis * UV.y * CUSTOM1.y * grow) * unit * live;
	} else if (kind < 5.5) {
		at += CUSTOM0.xyz * flown - vec3(0.0, 0.5 * CUSTOM2.w * ht * ht, 0.0);
		at.xz += vec2(sin(t * 3.0 + CUSTOM2.z * 40.0), cos(t * 2.4 + CUSTOM2.z * 60.0)) * 0.5 * min(t, 1.0);
		at.y = max(at.y, 0.12);
		w = (MODEL_MATRIX * vec4(at, 1.0)).xyz;
		float a = CUSTOM1.z + CUSTOM1.w * t;
		float flip = 0.35 + 0.65 * abs(cos(a * 1.3));
		vec2 q = vec2(UV.x * flip * 0.62, UV.y);
		float size = max(CUSTOM1.x * unit, distance(w, CAMERA_POSITION_WORLD) * 0.0035) * (1.0 - smoothstep(0.65, 1.0, p));
		near = smoothstep(1.0, 3.0, distance(w, CAMERA_POSITION_WORLD));
		w += (right * (q.x * cos(a) - q.y * sin(a)) + up * (q.x * sin(a) + q.y * cos(a))) * size * live;
	} else if (kind < 6.5) {
		float grow = smoothstep(0.0, 0.16, p) * (1.0 - 0.45 * smoothstep(0.35, 1.0, p));
		vec3 go = vec3(CUSTOM0.x, 0.0, CUSTOM0.z);
		float run = CUSTOM1.y * (1.0 - pow(1.0 - clamp(p, 0.0, 1.0), 2.6));
		at += go * (run + UV.y * UV.y * CUSTOM1.z * grow);
		at.y += UV.y * CUSTOM1.x * grow;
		w = (MODEL_MATRIX * vec4(at, 1.0)).xyz;
		near = smoothstep(2.0, 7.0, distance(w, CAMERA_POSITION_WORLD));
	} else if (kind < 7.5) {
		// The tail lies on the strip: it comes down in the first instants and whips.
		float s = UV.y;
		float down = 1.0 - clamp(t / 0.06, 0.0, 1.0);
		float width = CUSTOM1.y * 0.5 * (0.30 + 0.95 * smoothstep(0.0, 0.62, s)) * sqrt(max(1.0 - pow(clamp((s - 0.66) / 0.34, 0.0, 1.0), 2.0), 0.0));
		vec3 q = at + vec3(sin(s * 6.0 - t * 11.0) * 0.8 * s * exp(-t * 2.2), 1.1 + abs(sin(s * 8.0 - t * 15.0)) * 1.5 * s * exp(-t * 4.5) + down * s * 9.0, s * CUSTOM1.x);
		w = (MODEL_MATRIX * vec4(q, 1.0)).xyz;
		vec3 way = normalize(MODEL_MATRIX[2].xyz);
		vec3 eye = CAMERA_POSITION_WORLD - w;
		vec3 side = normalize(cross(way, eye) + vec3(0.0001, 0.0, 0.0));
		near = smoothstep(2.0, 8.0, length(eye));
		w += side * UV.x * width * unit;
		v_b.z = s;
	} else if (kind < 8.5) {
		w = (MODEL_MATRIX * vec4(at, 1.0)).xyz;
		for (int i = 0; i < 4; i++) {
			live *= step(safe[i].z + CUSTOM1.x * 0.6, distance(at.xz, safe[i].xy));
		}
		vec3 eye = CAMERA_POSITION_WORLD - w;
		vec3 side = normalize(vec3(eye.z, 0.0, -eye.x) + vec3(0.0001, 0.0, 0.0));
		near = smoothstep(2.0, 9.0, length(eye.xz));
		w += (side * UV.x * CUSTOM1.x * (1.0 - 0.5 * smoothstep(0.3, 1.0, p)) + vec3(0.0, UV.y * CUSTOM1.y, 0.0)) * live * unit;
	} else {
		w = (MODEL_MATRIX * vec4(at, 1.0)).xyz;
		vec3 eye = CAMERA_POSITION_WORLD - w;
		float size = mix(CUSTOM1.x, CUSTOM1.y, 1.0 - pow(1.0 - clamp(p, 0.0, 1.0), 3.0)) * unit;
		near = smoothstep(1.0, 4.0 + size * 0.6, length(eye));
		w += (right * UV.x + up * UV.y) * size * live + normalize(eye) * min(1.0, length(eye) * 0.2);
	}
	if (kind > 3.5 && kind < 6.5) {
		for (int i = 0; i < 4; i++) {
			near *= smoothstep(safe[i].z - 0.5, safe[i].z + 0.8, distance(at.xz, safe[i].xy) + step(safe[i].z, 0.0) * 9.0);
		}
	}
	v_a = vec4(kind, p, CUSTOM2.y, CUSTOM2.z);
	v_b.y = near;
	v_power = COLOR.a;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}

void fragment() {
	float kind = v_a.x;
	float p = v_a.y;
	float t = v_b.x;
	if (t < 0.0 || p > 1.0) discard;
	float tone = v_a.z;
	float seed = v_a.w;
	vec2 uv = v_uv;
	vec3 col = vec3(1.0);
	float a = 0.0;
	if (kind < 0.5) {
		// Torn, burnt ground: ragged, veined with fire that dies away; it heals from its edge.
		float r = length(uv);
		vec2 m = uv * v_b.z * 0.11 + vec2(seed);
		float n = texture(grain, m).r;
		vec4 fine = texture(grain, m * 2.3);
		float open = 1.0 - exp(-t * 14.0);
		float gone = smoothstep(0.55, 1.0, p);
		float in_ = open * (1.0 - gone * 0.9) * 0.94 - r - (n - 0.5) * 0.42 - (fine.b - 0.4) * 0.14;
		a = smoothstep(0.0, 0.05, in_) * v_power * (1.0 - smoothstep(0.93, 1.0, r));
		float heat = exp(-t * 2.6);
		float vein = 1.0 - smoothstep(0.05, 0.10 + 0.32 * heat, fine.g);
		float hot = clamp(vein * (0.32 + 0.75 * heat) + heat * (1.0 - r) * 0.55, 0.0, 1.0);
		col = mix(vec3(0.13, 0.05, 0.14) + fine.b * 0.10, fox_ramp(tone, hot), smoothstep(0.06, 0.24, hot));
		// Its lip glows.
		float lip = 1.0 - smoothstep(0.02, 0.11, in_);
		col = mix(col, fox_ramp(tone, 0.45 + 0.3 * heat), lip * (0.35 + 0.65 * heat));
	} else if (kind < 1.5) {
		float x = abs(uv.x);
		float head = t * v_b.z - uv.y;
		if (head < 0.0) discard;
		float born = smoothstep(0.0, 1.0, uv.y);
		float gone = smoothstep(0.55, 1.0, p);
		float n = texture(grain, vec2(uv.y * 0.19 + seed, uv.x * 0.07 + seed)).r;
		float wide = 0.66 * smoothstep(0.0, 2.0, head) * smoothstep(0.12, 0.8, n) * (1.0 - gone) * mix(0.4, 1.0, born);
		float slit = 1.0 - smoothstep(wide * 0.8, wide + 0.06, x);
		float rim = 1.0 - smoothstep(wide, wide + 0.32 * (1.0 - gone) + 0.01, x);
		float heat = clamp(exp(-t * 1.5) * 0.62 + exp(-head * 0.35) * 0.6 + (0.3 - x) * 0.5, 0.0, 1.0);
		a = max(rim * 0.85, slit) * v_power;
		col = mix(vec3(0.09, 0.01, 0.07), fox_ramp(tone, heat), slit);
	} else if (kind < 2.5) {
		// A brush drawn once round: a solid front, streaks behind it.
		float n = texture(grain, vec2(uv.x * 6.0 + seed, uv.y * 0.35 - p * 0.3)).r;
		float n2 = texture(grain, vec2(uv.x * 17.0, uv.y * 0.6 - p * 0.5)).b;
		float front = smoothstep(0.60, 0.74, uv.y + (n - 0.5) * 0.16) * (1.0 - smoothstep(0.95, 1.0, uv.y));
		float wake = pow(uv.y, 1.8) * smoothstep(0.30, 0.62, n * 0.7 + n2 * 0.4) * (1.0 - smoothstep(0.92, 1.0, uv.y));
		float out_ = 1.0 - smoothstep(0.4, 1.0, p);
		float d = clamp(front * 0.42 + smoothstep(0.80, 0.90, uv.y) * 0.45 + wake * 0.4 - p * 0.20, 0.0, 1.0);
		a = clamp(max(front, wake * 0.85), 0.0, 1.0) * out_ * v_power;
		col = fox_ramp(tone, d);
	} else if (kind < 3.5) {
		// Claw light: white-hot on its edge, gold, vermilion, dry strokes of ink where it began.
		float sweep = max(v_b.z, 0.001);
		float stay = max(v_b.w, 0.01);
		float behind = t / sweep - uv.x;
		if (behind < 0.0) discard;
		float old = clamp(behind * sweep / stay, 0.0, 1.0);
		float v = uv.y;
		float n = texture(grain, vec2(uv.x * 0.9 + seed, v * 0.55 + t * 0.35)).r;
		float n2 = texture(grain, vec2(uv.x * 0.42 - t * 0.12 + seed, v * 2.1)).b;
		float streak = n * 0.5 + n2 * 0.65;
		float d = v * 0.92 + (streak - 0.5) * 0.62 - old * 1.15 + 0.10;
		float edge = smoothstep(0.86, 0.95, v) * (1.0 - old);
		a = smoothstep(0.10, 0.20, max(d, edge)) * (1.0 - smoothstep(0.985, 1.0, v));
		float x = clamp(d * 0.86, 0.0, 1.0);
		col = fox_ramp(tone, max(x, edge));
		// Foxfire runs along its back.
		float fox = smoothstep(0.52, 0.70, n) * smoothstep(0.55, 0.15, v) * (1.0 - old);
		col = mix(col, fox_ramp(1.0, 0.25 + 0.6 * n2), fox * 0.85);
		float head = exp(-behind * 16.0) * (1.0 - smoothstep(1.0, 1.4, t / sweep));
		col = mix(col, vec3(1.0, 0.99, 0.92), head);
		a = max(a, head * smoothstep(0.0, 0.15, v)) * v_b.y * v_power;
	} else if (kind < 4.5) {
		// Three tongues from one root, each with its own height and sway.
		float y = uv.y;
		float n = texture(grain, vec2(uv.x * 0.30 + seed, y * 0.45 - t * 1.25)).r;
		float n2 = texture(grain, vec2(uv.x * 0.75 + seed * 3.0, y * 1.05 - t * 2.1)).b;
		float d = -1.0;
		for (int i = 0; i < 3; i++) {
			float f = float(i) - 1.0;
			float top = i == 1 ? 1.0 : 0.52 + 0.26 * fract(seed * (7.3 + float(i) * 5.1));
			float h = y / top;
			float mid = f * (0.40 + 0.16 * h) + sin(h * 4.2 + seed * 40.0 + f * 2.0 - t * 11.0) * 0.17 * h;
			float body = (i == 1 ? 0.62 : 0.40) * sqrt(max(1.0 - h, 0.0)) * (0.62 + 0.38 * smoothstep(0.0, 0.25, h));
			d = max(d, (1.0 - abs(uv.x - mid) / max(body, 0.02) - 0.25 * h) * step(h, 0.98) - step(0.98, h));
		}
		d = d * 0.92 - (n - 0.38) * (0.40 + 1.0 * y) - (n2 - 0.4) * 0.55 - smoothstep(0.35, 1.0, p) * 1.05;
		// Its root is round: it stands on the ground, not on a line.
		d -= 1.0 - smoothstep(0.0, 0.10, y - 0.09 * uv.x * uv.x - 0.01);
		a = smoothstep(0.02, 0.08, d) * (1.0 - smoothstep(0.72, 0.96, p)) * v_b.y * v_power;
		col = fox_ramp(tone, d * 0.95 + 0.06 + (1.0 - y) * 0.12);
	} else if (kind < 5.5) {
		// A petal of flame: round below, drawn to a point.
		float y = uv.y * 0.5 + 0.5;
		float half_ = 0.95 * sqrt(max(y, 0.0)) * pow(max(1.0 - y, 0.0), 0.7) * 1.7;
		float d = half_ - abs(uv.x);
		a = smoothstep(0.0, 0.12, d) * v_b.y * v_power;
		col = fox_ramp(tone, clamp(0.30 + d * 1.0 - p * 0.2, 0.0, 1.0));
	} else if (kind < 6.5) {
		float h = uv.y;
		float n = texture(grain, vec2(uv.x * 0.10 + seed, h * 0.35 - t * 0.85)).r;
		float n2 = texture(grain, vec2(uv.x * 0.30, h * 0.6 - t * 1.6)).b;
		float d = 1.02 - h * 1.05 - (n - 0.32) * (0.5 + 1.1 * h) - (n2 - 0.4) * 0.45 - smoothstep(0.3, 1.0, p) * 1.1;
		// Its foot licks along the ground, it does not stand on a line.
		d -= 1.4 * (1.0 - smoothstep(0.0, 0.045, h - (n2 - 0.25) * 0.11));
		a = smoothstep(0.02, 0.10, d) * (1.0 - smoothstep(0.60, 0.92, p)) * v_b.y * v_power;
		col = fox_ramp(tone, d * 0.95);
	} else if (kind < 7.5) {
		// A fox's tail of flame: long combed strands, vermilion and gold, its tip foxfire.
		float s = v_b.z;
		float x = uv.x;
		float n = texture(grain, vec2(x * 0.45 + seed, s * 2.1 - t * 1.4)).r;
		float hair = texture(grain, vec2(x * 1.25 + sin(s * 7.0 - t * 5.0) * 0.12, s * 0.9 - t * 0.7)).b;
		float burnt = smoothstep(0.15, 1.0, p) * 1.5 - (1.0 - s) * 0.25;
		float d = 1.0 - abs(x) * 0.95 - (n - 0.36) * 0.85 - max(burnt, 0.0);
		a = smoothstep(0.03, 0.10, d) * smoothstep(0.0, 0.05, s) * v_b.y * v_power;
		float x2 = d * 0.74 + (hair - 0.42) * 0.55 + 0.10;
		col = mix(fox_ramp(tone, x2), fox_ramp(1.0, x2 + 0.14), smoothstep(0.66, 0.80, s + (n - 0.5) * 0.25) * tail_tip);
	} else if (kind < 8.5) {
		float x = abs(uv.x);
		float fall = smoothstep(0.0, 0.10, t - (1.0 - uv.y) * 0.08);
		float n = texture(grain, vec2(uv.x * 0.4 + seed, uv.y * 1.3 + t * 2.6)).r;
		float body = 1.0 - smoothstep(0.45, 1.0, x + (n - 0.5) * 0.35);
		float core = 1.0 - smoothstep(0.10, 0.34, x);
		float gone = smoothstep(0.35, 1.0, p);
		float d = body * 0.34 + core * 0.55 + (n - 0.5) * 0.35 - gone * 0.45;
		col = fox_ramp(tone, clamp(d, 0.0, 1.0));
		a = clamp(body * 0.85 + core * 0.3, 0.0, 1.0) * (1.0 - gone * gone) * fall * v_b.y * v_power * (1.0 - smoothstep(0.7, 1.0, uv.y));
	} else {
		float r = length(uv);
		float ang = atan(uv.y, uv.x);
		float ray = 0.1 + smoothstep(0.30, 0.68, textureLod(grain, vec2(ang / FULL * 6.0 + seed, seed + p * 0.25), 1.0).r);
		float d = pow(max(1.0 - r, 0.0), 1.5) * (0.75 + 0.6 * ray) * (1.0 - p) * 1.5;
		a = smoothstep(0.04, 0.5, d) * v_power * v_b.y;
		col = fox_ramp(tone, clamp(d * 1.1, 0.0, 1.0));
	}
	if (a < 0.004) discard;
	a = clamp(a, 0.0, 1.0);
	ALBEDO = col * a;
	ALPHA = a;
}
