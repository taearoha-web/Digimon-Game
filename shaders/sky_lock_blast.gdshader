shader_type spatial;
// Where the rockets of ล็อกเป้าจากฟ้า land: every blow of the skill in one or two draws. One
// blast is a scorched star on the ground, a shock ring, a forked bolt out of the sky, smoke
// that rolls out in solid puffs, sparks, chips of the ground that jump, and a cartoon burst.
// An instance's matrix holds numbers, not a place: its offset from the mark (or its place),
// then when it bursts, its size, a seed, then where in the storm its bolt comes from (from
// its foot); INSTANCE_CUSTOM.x the mark (-1: none).
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always, shadows_disabled, fog_disabled, skip_vertex_transform;
#include "sky_lock.gdshaderinc"
// 1: the great blow (red and gold in it), 0: a ripple (all lime).
uniform float great = 0.0;
varying flat float role;
varying vec2 p;
varying float age;
varying float seed;
varying float k;

const float STAR = 0.0;
const float RING = 1.0;
const float BOLT = 2.0;
const float SMOKE = 3.0;
const float SPARK = 4.0;
const float BURST = 5.0;
const float CHIP = 6.0;

void vertex() {
	role = floor(UV2.x + 0.5);
	p = UV;
	vec3 at = MODEL_MATRIX[0].xyz;
	float size = MODEL_MATRIX[1].y;
	seed = MODEL_MATRIX[1].z;
	age = now - MODEL_MATRIX[1].x;
	float ground = at.y;
	bool dead = false;
	if (INSTANCE_CUSTOM.x > -0.5) {
		int i = int(INSTANCE_CUSTOM.x + 0.5);
		at += marks[i].xyz;
		ground = feet[i].x;
		dead = feet[i].w < MODEL_MATRIX[1].x - 0.6;
	}
	vec3 foot = vec3(at.x, ground, at.z);
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	vec3 w = foot;
	vec3 n = NORMAL;
	vec4 c = CUSTOM0;
	k = 0.0;
	bool off = dead || age < 0.0;
	float ca = cos(seed * 6.2832);
	float sa = sin(seed * 6.2832);
	if (role < 0.5) {
		off = off || age > 1.5;
		float s = size * 1.75 * (1.0 - pow(1.0 - clamp(age / 0.12, 0.0, 1.0), 3.0));
		w += vec3(VERTEX.x * ca - VERTEX.y * sa, 0.11, VERTEX.x * sa + VERTEX.y * ca) * vec3(s, 1.0, s);
	} else if (role < 1.5) {
		off = off || age > 0.55;
		w += vec3(VERTEX.x, 0.14, VERTEX.y) * vec3(size * 3.1, 1.0, size * 3.1);
	} else if (role < 2.5) {
		// It strikes, dies, strikes again the other way round.
		float again = step(0.11, age);
		off = off || age > 0.3 || (age > 0.075 && age < 0.11);
		float flip = (again > 0.5 ? -1.0 : 1.0) * (seed > 0.5 ? -1.0 : 1.0);
		float thin = mix(1.0, 0.3, smoothstep(0.11, 0.3, age)) * mix(1.0, 0.7, again);
		// c.xy the bolt's own line, VERTEX.x how far from it.
		w += MODEL_MATRIX[2].xyz * c.y + right * (c.x * flip * (0.8 + 0.5 * hash1(seed + again)) + VERTEX.x * thin * size);
	} else if (role < 3.5) {
		k = clamp((age - 0.05 - c.w * 0.08) / (0.72 + 0.4 * c.w), 0.0, 1.0);
		off = off || k <= 0.0 || k >= 1.0;
		float go = 1.0 - pow(1.0 - k, 3.0);
		vec3 d = vec3(c.x * ca - c.z * sa, c.y, c.x * sa + c.z * ca);
		w += vec3(d.x, 0.0, d.z) * size * (0.4 + 0.55 * go) + vec3(0.0, size * (0.06 + d.y * go * 0.75 + 0.8 * k * k), 0.0);
		// It swells at once and melts from then on, still round: a puff of a cartoon, not a rock.
		float r = size * (0.2 + 0.34 * c.w) * smoothstep(0.0, 0.16, k) * (1.0 - smoothstep(0.25, 1.0, k));
		w += VERTEX * r * puff(VERTEX, c.w + seed, now);
	} else if (role < 4.5) {
		float life = 0.35 + 0.35 * c.w;
		k = clamp(age / life, 0.0, 1.0);
		off = off || k >= 1.0;
		vec3 d = vec3(c.x * ca - c.z * sa, c.y, c.x * sa + c.z * ca);
		float speed = size * (4.0 + 4.0 * c.w);
		vec3 q = d * speed * (1.0 - exp(-3.2 * age)) / 3.2 - vec3(0.0, 3.5 * age * age, 0.0);
		vec3 v = d * speed * exp(-3.2 * age) - vec3(0.0, 7.0 * age, 0.0);
		vec3 eye = normalize(CAMERA_POSITION_WORLD - (at + q));
		vec3 run = normalize(v);
		vec3 side = normalize(cross(run, eye));
		float s = size * 0.085 * (1.0 - k * k);
		w = at + q + side * VERTEX.x * s + run * VERTEX.y * s * (1.6 + 2.6 * (1.0 - k));
	} else if (role < 5.5) {
		k = clamp(age / 0.24, 0.0, 1.0);
		off = off || k >= 1.0;
		// Out at once, then its spikes thin away.
		float s = size * 1.15 * (0.55 + 0.6 * (1.0 - pow(1.0 - k, 4.0)));
		float r = length(VERTEX.xy);
		vec2 q = VERTEX.xy * mix(1.0, r > 0.5 ? 1.05 : 0.12, smoothstep(0.3, 1.0, k));
		q = vec2(q.x * ca - q.y * sa, q.x * sa + q.y * ca) * s;
		w = at + right * q.x + up * q.y + normalize(CAMERA_POSITION_WORLD - at) * size * 0.8;
	} else {
		float life = 0.45 + 0.3 * c.w;
		k = clamp((age - 0.02) / life, 0.0, 1.0);
		off = off || k <= 0.0 || k >= 1.0;
		vec3 d = vec3(c.x * ca - c.z * sa, 0.0, c.x * sa + c.z * ca);
		float a = age * (6.0 + 8.0 * c.w);
		vec3 v = VERTEX;
		v.xy = vec2(v.x * cos(a) - v.y * sin(a), v.x * sin(a) + v.y * cos(a));
		n.xy = vec2(n.x * cos(a) - n.y * sin(a), n.x * sin(a) + n.y * cos(a));
		w += d * size * (0.9 + 1.5 * k) + vec3(0.0, size * c.y * 4.0 * k * (1.0 - k), 0.0) + v * size * (0.12 + 0.08 * c.w) * (1.0 - smoothstep(0.6, 1.0, k));
	}
	if (off) {
		VERTEX = NOWHERE;
	} else {
		VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
		NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	}
}

float star(vec2 q, float points, float inner, float turn) {
	float a = atan(q.y, q.x) + turn;
	float s = abs(fract(a / 6.2832 * points) - 0.5) * 2.0;
	return length(q) - mix(inner, 1.0, s * s * s);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	if (dot(n, VIEW) < 0.0) {
		n = -n;
	}
	vec3 hot = mix(lime.rgb, gold.rgb, great);
	vec3 col;
	float a = 1.0;
	float px = max(fwidth(p.x) + fwidth(p.y), 0.0001) * 0.75;
	if (role < 0.5) {
		// The scorched star: eight points, long and short, its cracks cooling from white to red.
		float r = length(p);
		float d = min(star(p, 4.0, 0.3, 0.0), star(p * 1.45, 4.0, 0.36, 0.785) / 1.45);
		float body = 1.0 - smoothstep(-px, px, d + 0.06);
		float edge = (1.0 - smoothstep(-px, px, d)) - body;
		float an = atan(p.y, p.x);
		float crack = 1.0 - smoothstep(0.015, 0.03 + px, abs(sin(an * 4.0 + sin(r * 17.0 + seed * 9.0) * 0.35)) * r - 0.012 * (1.0 - r));
		float cool = smoothstep(0.15, 1.25, age);
		vec3 ember = mix(mix(pale.rgb, hot, smoothstep(0.0, 0.3, cool)), red.rgb * 0.8, smoothstep(0.3, 0.9, cool) * (0.4 + 0.6 * great));
		col = mix(deep.rgb * 0.6, ember, max(crack * (1.0 - smoothstep(0.6, 1.0, cool)), edge * (1.0 - smoothstep(0.35, 0.8, cool))));
		a = max(body * 0.62, edge * 0.9) * (1.0 - smoothstep(1.0, 1.5, age));
	} else if (role < 1.5) {
		float t = clamp(age / 0.55, 0.0, 1.0);
		float e = 1.0 - pow(1.0 - t, 3.0);
		float r = length(p);
		float an = atan(p.y, p.x);
		// A jagged front, a thin second ring behind it.
		float jag = (abs(fract(an / 6.2832 * 14.0 + seed) - 0.5) - 0.25) * 0.07;
		float w = mix(0.11, 0.018, e);
		float d = abs(r - mix(0.12, 0.9, e) + jag) - w;
		float d2 = abs(r - mix(0.05, 0.66, e)) - w * 0.45;
		float line = 1.0 - smoothstep(-px, px, min(d, d2));
		float ink = 1.0 - smoothstep(-px, px, min(d, d2) - 0.022);
		col = mix(teal.rgb, mix(hot, pale.rgb, 1.0 - smoothstep(-w, -w * 0.35, d)), line);
		a = max(line, ink * 0.7) * (1.0 - smoothstep(0.55, 1.0, t));
	} else if (role < 2.5) {
		// White, then its colour, then a halo that thins out.
		float x = abs(p.x);
		float w = max(fwidth(p.x), 0.0001);
		float body = 1.0 - smoothstep(0.46 - w, 0.46 + w, x);
		col = mix(hot, pale.rgb, 1.0 - smoothstep(0.24 - w, 0.24 + w, x));
		a = max(body, (1.0 - smoothstep(0.4, 1.0, x)) * 0.5) * (1.0 - smoothstep(0.2, 0.3, age));
	} else if (role < 3.5) {
		float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
		float up = n.y * 0.5 + 0.5;
		col = mix(soot.rgb, smoke.rgb, smoothstep(0.3, 0.42, up + n.x * -0.1));
		col = mix(col, mist.rgb, smoothstep(0.66, 0.74, up + n.x * -0.1));
		// Fire under it at first, gone as it cools.
		float fire = (1.0 - smoothstep(0.08, 0.4, k)) * (1.0 - smoothstep(0.35, 0.95, up));
		col = mix(col, mix(red.rgb, hot, 0.4 + fire * 0.6), fire * 0.85);
		// Its edge is soft, and it thins as it goes.
		a = smoothstep(0.02, 0.4, facing) * (0.95 - 0.5 * smoothstep(0.5, 1.0, k));
	} else if (role < 4.5) {
		float d = abs(p.x) + abs(p.y) - 1.0;
		col = mix(pale.rgb, mix(hot, red.rgb, great * k), smoothstep(-0.6, 0.0, d) * 0.5 + k * 0.5);
		a = 1.0 - smoothstep(-px, px, d);
	} else if (role < 5.5) {
		// p.x: 0 at the heart, 1 on the outline.
		col = mix(pale.rgb, hot, smoothstep(0.3, 0.34, p.x));
		col = mix(col, mix(teal.rgb, red.rgb, great), smoothstep(0.8, 0.84, p.x));
		a = 1.0 - smoothstep(0.55, 1.0, k);
	} else {
		float band = bands(n, VIEW_MATRIX);
		col = mix(bronze.rgb * 0.45, mix(bronze.rgb, smoke.rgb, 0.45), band);
	}
	a *= shut;
	if (a < 0.06) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
