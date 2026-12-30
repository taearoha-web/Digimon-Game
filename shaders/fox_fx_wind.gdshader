shader_type spatial;
// The fox gathering a move (FoxFx.windup): light drawn into its mouth, its paw or its nine tail
// tips, streams of foxfire to the sky, and what is on its way down when the warning is full (the
// comets, the tails of fire). One mesh and one draw; the places are uniforms, so the light sits
// on the living body.
//   UV      the piece's own coordinates    UV2  x piece, y which place
//   COLOR   r a random number, g another, a its strength     CUSTOM0  sizes, w tone
//   piece 0 ember heart  1 drawn-in streak  2 closing ring  3 wisp on a tail tip  4 stream to the
//   goal  5 comet  6 falling tail  7 claw of light
render_mode unshaded, cull_disabled, blend_premul_alpha, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/fox_fx.gdshaderinc"
// Places on the body (world).
uniform vec3 spot[9];
// Where the comets land (world, w the second) and where the tails fall (direction, w the second).
uniform vec4 mark[14];
uniform vec3 goal = vec3(0.0, 40.0, 0.0);
uniform vec3 foot = vec3(0.0);
uniform float lead = 2.0;
// 0: comets come out of the sky, 1: off the tail tips.
uniform float near_by = 0.0;
// 1: the streams leave the tail tips and run up to the goal (the fox's fall).
uniform float lift = 0.0;
uniform float tail_len = 34.0;
uniform float tail_wide = 4.0;
// The size of the fox against the world boss (its little summoned kin: under 1).
uniform float unit = 1.0;
varying vec2 v_uv;
varying vec4 v_a;	// piece, tone, near fade, strength
varying vec3 v_b;	// own, seed, second

vec3 bend(vec3 a, vec3 b, vec3 c, float t) {
	return mix(mix(a, b, t), mix(b, c, t), t);
}

void vertex() {
	float piece = floor(UV2.x + 0.5);
	int i = int(UV2.y + 0.5);
	float k = clamp(age / max(lead, 0.05), 0.0, 1.0);
	float open = smoothstep(0.0, 0.85, k);
	// The gathering lets go with the blow.
	float held = 1.0 - smoothstep(0.0, 0.14, age - lead);
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	vec3 c = spot[i % 9];
	vec3 w = c;
	float power = COLOR.a;
	float own = 0.0;
	v_uv = UV;
	if (piece < 0.5) {
		float beat = 1.0 + 0.10 * sin(age * 13.0);
		vec3 eye = CAMERA_POSITION_WORLD - c;
		w = c + (right * UV.x + up * UV.y) * CUSTOM0.x * unit * open * beat * mix(1.6, 1.0, held) + normalize(eye) * min(CUSTOM0.y * unit, length(eye) * 0.3);
		power *= held * smoothstep(0.0, 0.1, k);
	} else if (piece < 1.5) {
		// Spiralling in, a streak along its own way.
		float run = fract(COLOR.r * 5.3 + age * mix(0.7, 1.3, COLOR.g) * (0.7 + 0.7 * k));
		float a0 = COLOR.r * FULL * 3.0;
		float r0 = CUSTOM0.x * unit * mix(0.6, 1.0, COLOR.g);
		vec3 q[2];
		for (int j = 0; j < 2; j++) {
			float u = clamp(run - float(j) * 0.09, 0.0, 1.0);
			float r = r0 * (1.0 - u) * (1.0 - u * 0.4);
			float a = a0 + u * 3.6;
			vec3 dir = normalize(vec3(cos(a), (COLOR.g - 0.42) * 1.6, sin(a)));
			q[j] = c + dir * r;
			q[j].y = max(q[j].y, foot.y + 0.3 * unit);
		}
		vec3 at = mix(q[1], q[0], UV.y * 0.5 + 0.5);
		vec3 side = normalize(cross(q[0] - q[1], CAMERA_POSITION_WORLD - at) + vec3(0.0001, 0.0, 0.0));
		w = at + side * UV.x * CUSTOM0.y * unit * (0.5 + 0.5 * k);
		power *= smoothstep(0.0, 0.2, run) * smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.92, 1.0, k));
	} else if (piece < 2.5) {
		float u = fract(COLOR.r + age * 0.9);
		float r = CUSTOM0.x * (1.0 - u);
		if (CUSTOM0.z > 0.5) {
			// A roar's ring runs outwards, once.
			u = clamp((age - COLOR.r) / 0.85, 0.0, 1.0);
			r = CUSTOM0.x * (1.0 - (1.0 - u) * (1.0 - u));
			power *= (1.0 - smoothstep(0.35, 1.0, u)) * step(0.001, u);
		} else {
			power *= smoothstep(0.0, 0.3, u) * smoothstep(0.05, 0.2, k) * held;
		}
		w = c + (right * VERTEX.x + up * VERTEX.y) * unit * max(r + (UV.y - 0.5) * CUSTOM0.y * (0.35 + u), 0.0);
		own = -CUSTOM0.z;
	} else if (piece < 3.5) {
		vec3 eye = CAMERA_POSITION_WORLD - c;
		vec3 side = normalize(vec3(eye.z, 0.0, -eye.x) + vec3(0.0001, 0.0, 0.0));
		float g = mix(0.45, 1.0, open) * smoothstep(0.0, 0.1, k);
		w = c + side * UV.x * CUSTOM0.x * unit * g + vec3(0.0, (UV.y - 0.22) * CUSTOM0.y * unit * g * (0.9 + 0.1 * sin(age * 11.0 + COLOR.r * 9.0)), 0.0);
		w += normalize(eye) * 0.8 * unit;
		power *= held;
	} else if (piece < 4.5) {
		float s = mix(lift * k * k, 1.0, UV.y);
		vec3 mid = mix(c, goal, 0.35) + (c - foot) * vec3(0.55, 0.0, 0.55);
		vec3 at = bend(c, mid, goal, s);
		vec3 next = bend(c, mid, goal, s + 0.02);
		vec3 side = normalize(cross(next - at, CAMERA_POSITION_WORLD - at) + vec3(0.0001, 0.0, 0.0));
		float sway = sin(s * 9.0 - age * 6.0 + COLOR.r * 20.0) * 0.8 * unit * s * (1.0 - s);
		w = at + side * (UV.x * CUSTOM0.x * unit * mix(1.0, 0.45, s) * sqrt(smoothstep(0.0, 0.16, UV.y)) + sway);
		own = UV.y;
		power *= smoothstep(0.0, 0.03, k * 2.4 - s) * held;
	} else if (piece < 5.5) {
		vec4 m = mark[i];
		float span = mix(0.62, 0.75, near_by);
		float u = clamp((age - (m.w - span)) / span, 0.0, 1.0);
		vec3 from = m.xyz + vec3(-9.0 + 18.0 * COLOR.r, 46.0, -14.0) * unit;
		vec3 tip = spot[i % 9];
		float s0 = max(u - (1.0 - UV.y) * 0.34, 0.0);
		vec3 a0;
		vec3 a1;
		if (near_by > 0.5) {
			vec3 over = mix(tip, m.xyz, 0.5) + vec3(0.0, 9.0 * unit, 0.0);
			a0 = bend(tip, over, m.xyz, s0);
			a1 = bend(tip, over, m.xyz, min(s0 + 0.03, 1.0));
		} else {
			a0 = mix(from, m.xyz, s0 * s0);
			a1 = mix(from, m.xyz, (s0 + 0.03) * (s0 + 0.03));
		}
		vec3 side = normalize(cross(a1 - a0, CAMERA_POSITION_WORLD - a0) + vec3(0.0001, 0.0, 0.0));
		w = a0 + side * UV.x * CUSTOM0.x * unit * smoothstep(0.0, 0.7, UV.y);
		own = UV.y;
		power *= step(0.001, u) * step(age, m.w + 0.02) * step(0.5, m.w * 10.0);
	} else if (piece < 6.5) {
		// The tail of fire swings down onto its strip, the tip last.
		vec4 m = mark[i];
		float u = clamp((age - (m.w - 0.42)) / 0.42, 0.0, 1.0);
		float s = UV.y;
		float lag = clamp(u * 1.25 - s * 0.25, 0.0, 1.0);
		float a = mix(1.45, 0.0, lag * lag * lag);
		vec3 dir = vec3(m.x, 0.0, m.z);
		vec3 at = foot + (dir * cos(a) + vec3(0.0, sin(a), 0.0)) * s * tail_len + vec3(0.0, 1.2 * unit, 0.0);
		vec3 way = normalize(dir * cos(a) + vec3(0.0, sin(a), 0.0));
		vec3 side = normalize(cross(way, CAMERA_POSITION_WORLD - at) + vec3(0.0001, 0.0, 0.0));
		float width = tail_wide * 0.5 * (0.30 + 0.95 * smoothstep(0.0, 0.62, s)) * sqrt(max(1.0 - pow(clamp((s - 0.66) / 0.34, 0.0, 1.0), 2.0), 0.0));
		w = at + side * UV.x * width;
		own = s;
		power *= smoothstep(0.0, 0.3, u) * step(age, m.w + 0.03) * step(0.5, m.w * 10.0);
	} else {
		// Three claws of light growing out of the paw.
		vec3 eye = CAMERA_POSITION_WORLD - c;
		float fan = (COLOR.r - 0.5) * 1.5;
		float s = UV.y;
		vec2 q = vec2(sin(fan) + s * s * 0.35, cos(fan)) * s * CUSTOM0.y * unit * open;
		vec2 n = vec2(cos(fan), -sin(fan));
		q += n * UV.x * CUSTOM0.x * unit * (1.0 - s) * open;
		w = c + right * q.x - up * q.y * 0.55 + (up * 0.3 + normalize(eye) * 2.0) * unit;
		own = s;
		power *= held * smoothstep(0.1, 0.3, k);
	}
	v_a = vec4(piece, CUSTOM0.w, smoothstep(1.5, 7.0, distance(w, CAMERA_POSITION_WORLD)), power);
	v_b = vec3(own, COLOR.r, piece > 1.5 && piece < 2.5 ? own : k);
	if (power < 0.004) {
		w = c;
	}
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}

void fragment() {
	float piece = v_a.x;
	float tone = v_a.y;
	vec2 uv = v_uv;
	float s = v_b.x;
	float seed = v_b.y;
	vec3 col = vec3(1.0);
	float a = 0.0;
	if (piece < 0.5) {
		float r = length(uv);
		float ang = atan(uv.y, uv.x);
		// A heart of light in a whirl of flame.
		float n = texture(grain, uv * 0.35 / max(r, 0.12) + vec2(age * 0.2, r * 0.5 - age * 0.9)).r;
		float arms = 0.5 + 0.5 * sin(ang * 5.0 + r * 9.0 + age * 9.0);
		float d = 1.05 - r * (1.15 + 0.35 * n) - (1.0 - arms) * 0.28 * smoothstep(0.25, 0.8, r);
		d = max(d, 1.35 - r * 3.4);
		a = smoothstep(0.02, 0.14, d) * (1.0 - smoothstep(0.92, 1.0, r));
		col = fox_ramp(tone, d * 1.05);
	} else if (piece < 1.5) {
		float x = abs(uv.x);
		float y = uv.y * 0.5 + 0.5;
		float d = y * (1.0 - x * 0.9);
		a = smoothstep(0.02, 0.2, d);
		col = fox_ramp(tone, 0.25 + d * 0.75);
	} else if (piece < 2.5) {
		float v = abs(uv.y - 0.5) * 2.0;
		float n = texture(grain, vec2(uv.x * 3.0, age * 0.4)).r;
		if (v_b.z < 0.0) {
			// The roar: a hard front of air, streaks torn out behind it.
			float n2 = texture(grain, vec2(uv.x * 9.0, uv.y * 0.22 - age * 0.9)).r;
			float front = smoothstep(0.80, 0.90, uv.y + (n - 0.5) * 0.10) * (1.0 - smoothstep(0.95, 1.0, uv.y));
			float torn = pow(uv.y, 1.5) * smoothstep(0.46, 0.66, n2) * (1.0 - smoothstep(0.92, 1.0, uv.y));
			a = max(front * 0.9, torn * 0.8);
			col = fox_ramp(tone, 0.30 + front * 0.6 + torn * 0.25);
		} else {
			// A stroke of the brush that does not close.
			a = (1.0 - smoothstep(0.3, 1.0, v + (n - 0.4) * 1.6)) * 0.9 * smoothstep(0.30, 0.52, n + 0.12);
			col = fox_ramp(tone, 0.80 - v * 0.6);
		}
	} else if (piece < 3.5) {
		float y = uv.y;
		float x = uv.x + sin(y * 5.0 + seed * 40.0 - age * 9.0) * 0.20 * y;
		float n = texture(grain, vec2(x * 0.25 + seed, y * 0.42 - age * 1.0)).r;
		float body = 0.98 * sqrt(max(1.0 - y, 0.0)) * smoothstep(-0.05, 0.30, y);
		float d = (1.0 - abs(x) / max(body, 0.02)) * 0.95 - (n - 0.38) * (0.3 + 0.9 * y);
		a = smoothstep(0.02, 0.10, d);
		col = fox_ramp(tone, d * 0.95 + 0.08);
	} else if (piece < 4.5) {
		float x = abs(uv.x);
		float n = texture(grain, vec2(uv.x * 0.4 + seed, s * 1.6 - age * 1.4)).r;
		float d = 1.0 - x - (n - 0.35) * 0.9;
		a = smoothstep(0.03, 0.14, d) * 0.92 * smoothstep(0.0, 0.05, s) * (1.0 - smoothstep(0.75, 1.0, s));
		col = fox_ramp(tone, d * 0.9 + 0.05);
	} else if (piece < 5.5) {
		// Head round and white, the trail combed out behind.
		float x = abs(uv.x);
		float n = texture(grain, vec2(uv.x * 0.45 + seed, s * 0.8 + age * 2.2)).r;
		float wide = s > 0.90 ? sqrt(max(1.0 - pow((s - 0.90) / 0.10, 2.0), 0.0)) : mix(0.35, 1.0, s / 0.90);
		float d = (1.0 - x / max(wide, 0.02)) * mix(0.55, 1.0, s) - (n - 0.32) * 0.9 * (1.0 - s * 0.75);
		a = smoothstep(0.02, 0.12, d) * smoothstep(0.0, 0.2, s);
		col = fox_ramp(tone, d * 0.85 + smoothstep(0.75, 0.95, s) * 0.35);
	} else if (piece < 6.5) {
		float x = uv.x;
		float n = texture(grain, vec2(x * 0.45 + seed, s * 2.1 - age * 1.4)).r;
		float hair = texture(grain, vec2(x * 1.25 + sin(s * 7.0 - age * 5.0) * 0.12, s * 0.9 - age * 0.7)).b;
		float d = 1.0 - abs(x) * 0.95 - (n - 0.36) * 0.85;
		a = smoothstep(0.03, 0.10, d) * smoothstep(0.0, 0.05, s);
		float x2 = d * 0.74 + (hair - 0.42) * 0.55 + 0.10;
		col = mix(fox_ramp(tone, x2), fox_ramp(1.0, x2 + 0.14), smoothstep(0.66, 0.80, s + (n - 0.5) * 0.25));
	} else {
		float x = abs(uv.x);
		float d = 1.0 - x;
		a = smoothstep(0.0, 0.12, d);
		col = fox_ramp(tone, 0.2 + d * 0.8);
	}
	a = clamp(a * v_a.z * v_a.w, 0.0, 1.0);
	if (a < 0.004) discard;
	ALBEDO = col * a;
	ALPHA = a;
}
