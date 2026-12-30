shader_type spatial;
// The petals of พายุกลีบโลหิต (combat/chatur_ult/_blood_petals.gd): hundreds of small curved
// blades, black with a glowing blood-red edge, in one MultiMesh that never changes. Where a
// petal is comes from the clock alone: it leaves the assassin's body from the feet up, runs in
// its stream, takes its place in the great flower, turns its edge down, falls to the spot
// where the assassin stands again, or (one in five) drifts to the ground and fades there.
// An instance's transform is not a place but the petal's own numbers (see vertex()).
// WebGL2 / Compatibility safe: opaque, no textures, no screen or depth reads.
render_mode unshaded, cull_disabled, skip_vertex_transform, shadows_disabled, fog_disabled;
#include "chatur_petals.gdshaderinc"
uniform vec4 ink : source_color = vec4(0.10, 0.025, 0.055, 1.0);
uniform vec4 wine : source_color = vec4(0.50, 0.02, 0.09, 1.0);
uniform vec4 blood : source_color = vec4(0.98, 0.09, 0.16, 1.0);
uniform vec4 hot : source_color = vec4(1.0, 0.74, 0.62, 1.0);
// The caster at the cast, where it stands again; the flower: its heart, the way it looks, its
// radius.
uniform vec3 start = vec3(0.0);
uniform vec3 goal = vec3(0.0);
uniform vec3 hub = vec3(0.0, 4.4, 0.0);
uniform vec3 axis = vec3(0.0, 0.8, 0.6);
uniform float bloom = 3.4;
// A petal's length; how wide a stream is; 1 .. 0 as the whole storm goes out early.
uniform float size = 1.0;
uniform float broad = 2.0;
uniform float left = 1.0;
// The beats, as in the kit's constants.
uniform float t_bloom = 2.55;
uniform float t_slow = 3.0;
uniform float t_turn = 3.2;
uniform float t_fall = 3.42;
varying vec2 at;
varying float kind;
varying float heat;
varying float heart;
varying float fire;
varying vec3 v_n;

struct Petal {
	int k;
	float lag;
	float seed;
	// In the flower: a petal of its crown (0 the heart .. 1 the rim), or -1 .. -2 in the
	// whirl round it.
	float f;
	float n;
	float high;
	float settle;
	vec2 off;
};

// A place on the figure: high 0 the feet, 1 the crown of the head.
vec3 figure(float high, float s) {
	float a = s * 40.0;
	float r = mix(0.24, 0.42, smoothstep(0.35, 0.7, high)) * (1.0 - 0.6 * smoothstep(0.85, 1.0, high));
	return vec3(cos(a) * r, 0.05 + high * 1.95, sin(a) * r);
}

// The flower's turn: fast, then slower and slower, then still.
float turned(float t) {
	float d = max(t - t_slow, 0.0);
	float s = 0.28;
	d = min(d, s);
	return 7.5 * (min(t, t_slow) - t_bloom) + 7.5 * (d - d * d / (2.0 * s));
}

// The flower's plane.
vec3 plane_u() { return normalize(cross(vec3(0.0, 1.0, 0.002), axis)); }

// Round the flower: out_ the direction from its heart, away how far (1 the crown's rim).
void seat(Petal q, float t, out vec3 out_, out float away) {
	float a;
	if (q.f >= 0.0) {
		a = q.n * 2.39996 + turned(t);
		away = (0.04 + 0.72 * sqrt(q.f)) * (1.0 + 0.3 * smoothstep(t_turn, t_turn + 0.2, t));
	} else {
		// Three arms that wind outwards, the outer parts slower.
		float g = -q.f - 1.0;
		away = 1.14 + 0.76 * g;
		a = float(q.k) * 2.0944 - g * 2.3 + (q.off.x + q.off.y) * 0.32 + turned(t) * (1.0 - 0.35 * g);
		away += q.off.y * 0.13;
	}
	vec3 u = plane_u();
	out_ = u * cos(a) + cross(axis, u) * sin(a);
}

vec3 place(Petal q, float t) {
	float p = heads[q.k] + rates[q.k] * (t - age) - q.lag * tail;
	vec3 c = stream(q.k, p);
	vec3 dir = stream(q.k, p + 0.06) - c;
	dir /= max(length(dir), 0.0001);
	vec3 side = cross(dir, vec3(0.0, 1.0, 0.0));
	side /= max(length(side), 0.05);
	vec3 top = cross(side, dir);
	// Across the stream: a flat band that twists as it flows, thin at both ends.
	float tw = p * 0.9 + t * 0.9 + float(q.k) * 2.1;
	// Keen at the head, loose and torn at the tail; one in seven flies wide of it.
	float env = 0.16 + 0.84 * smoothstep(0.0, 0.4, q.lag) + 0.35 * smoothstep(0.7, 1.0, q.lag);
	float stray = step(0.86, fract(q.seed * 23.7));
	vec2 o = q.off * vec2(1.0, 0.22 + 0.7 * stray) * broad * env * (1.0 + 0.9 * stray);
	// It flutters: no two keep the same line.
	o += vec2(sin(t * 5.0 + q.seed * 40.0), cos(t * 4.2 + q.seed * 70.0)) * 0.13;
	o = vec2(o.x * cos(tw) - o.y * sin(tw), o.x * sin(tw) + o.y * cos(tw));
	vec3 pos = c + side * o.x + top * o.y;
	pos.y = max(pos.y, 0.12 + 0.2 * q.seed);
	// Off the body, the feet first.
	float leave = 0.05 + q.high * 0.38 + q.seed * 0.07;
	float k = smoothstep(leave, leave + 0.45, t);
	if (k < 1.0) {
		vec3 b = figure(q.high, q.seed);
		vec3 round_ = vec3(-b.z, 0.35, b.x) / 0.4;
		pos = mix(start + b, pos, k) + round_ * sin(k * 3.1416) * 1.1;
	}
	// Up into the flower.
	float join = t_bloom + q.lag * 0.26;
	float kb = smoothstep(join, join + 0.42, t);
	if (kb > 0.0) {
		vec3 out_;
		float away;
		seat(q, t, out_, away);
		vec3 f = hub + drift + out_ * bloom * away;
		f += axis * (q.f >= 0.0 ? 0.7 - 1.25 * q.f : (q.seed - 0.5) * 0.7 - 0.35);
		pos = mix(pos, f, kb);
	}
	float s = max(t - t_fall, 0.0);
	if (q.settle < 0.5) {
		// Down together, winding into the one spot.
		float x = clamp((s - q.high * 0.1 - q.seed * 0.05) / 0.27, 0.0, 1.0);
		x *= x;
		float a = x * 2.4;
		vec3 to = goal + figure(q.high, q.seed);
		vec3 d = pos - to;
		d.xz = vec2(d.x * cos(a) - d.z * sin(a), d.x * sin(a) + d.z * cos(a));
		pos = to + d * (1.0 - x);
	} else {
		vec2 out2 = pos.xz - hub.xz - drift.xz;
		pos.xz += out2 * 0.5 * (1.0 - exp(-1.5 * s)) + vec2(sin(s * 2.6 + q.seed * 30.0), cos(s * 2.1 + q.seed * 47.0)) * 0.35 * min(s, 1.0);
		pos.y = max(pos.y - s * (2.4 + 1.5 * q.seed), 0.05 + 0.03 * q.seed);
	}
	return pos;
}

void vertex() {
	vec3 d0 = MODEL_MATRIX[0].xyz;
	vec3 d1 = MODEL_MATRIX[1].xyz;
	vec3 d2 = MODEL_MATRIX[2].xyz;
	Petal q;
	q.lag = d0.x;
	q.seed = d0.y;
	q.k = int(d0.z + 0.5);
	q.f = d1.x;
	q.n = d1.y;
	q.high = d1.z;
	q.settle = d2.x;
	q.off = d2.yz;
	float t = age;
	vec3 pos = place(q, t);
	vec3 run = pos - place(q, t - 0.03);
	float pace = length(run) / 0.03;
	vec3 along = pace > 0.05 ? normalize(run) : vec3(0.0, 1.0, 0.0);
	float s = max(t - t_fall, 0.0);

	// How it lies: its length along its flight, rolling with its neighbours like one school.
	float roll = sin(t * 5.0 - q.lag * 9.0 + float(q.k) * 2.0) * 0.8 + (q.seed - 0.5) * 1.9;
	vec3 face = vec3(0.0, 1.0, 0.0);
	// Many small ones, a few great ones.
	float grow = (0.42 + 1.0 * q.seed * q.seed) * (0.6 + 0.4 * smoothstep(0.0, 0.25, q.lag));
	float wide = 1.0;
	float join = t_bloom + q.lag * 0.26;
	float kb = smoothstep(join + 0.1, join + 0.42, t) * (1.0 - smoothstep(t_fall, t_fall + 0.12, t));
	float turn = smoothstep(t_turn, t_turn + 0.2, t);
	heart = 0.0;
	if (kb > 0.0) {
		vec3 out_;
		float away;
		seat(q, t, out_, away);
		vec3 lay;
		vec3 look;
		if (q.f >= 0.0) {
			// The crown: closed at the heart, wide open at the rim; it opens as it turns.
			float r = sqrt(q.f);
			float open = smoothstep(-0.35, 0.8, r - 0.55 * (1.0 - smoothstep(t_bloom + 0.35, t_slow + 0.2, t)));
			lay = normalize(mix(axis, out_, open) - axis * 0.35 * r * r * open + vec3(0.0001));
			look = normalize(mix(-out_, axis, open) + vec3(0.0001));
			grow = mix(grow, mix(0.9, 3.5, r) * bloom / 3.4 * (0.9 + 0.2 * q.seed), kb);
			wide = mix(1.0, 1.55, kb);
			heart = kb * (1.0 - 0.75 * smoothstep(0.1, 0.7, r));
		} else {
			lay = normalize(cross(axis, out_) - out_ * 0.35);
			look = axis;
			grow *= 1.0 + 0.25 * kb;
		}
		// Every edge turns to the ground.
		lay = normalize(mix(lay, vec3(0.0, -1.0, 0.0) + out_ * 0.1, turn) + vec3(0.0001));
		look = normalize(mix(look, out_, turn) + vec3(0.0001));
		// The crown's great petals draw in, slender: blades that hang apart, not a bell.
		if (q.f >= 0.0) {
			wide = mix(wide, 0.8, turn);
			grow = mix(grow, min(grow, 1.35), turn);
		}
		along = normalize(mix(along, lay, kb) + vec3(0.0001));
		face = normalize(mix(face, look, kb) + vec3(0.0001));
		roll *= 1.0 - kb * (q.f >= 0.0 ? 0.92 : 0.6);
	}
	float rest = 0.0;
	if (q.settle > 0.5 && s > 0.0) {
		// Drifting down it rocks and turns over; on the ground it lies flat.
		grow = min(grow, 0.95);
		rest = 1.0 - smoothstep(0.1, 0.5, pos.y);
		vec3 rock = vec3(cos(s * 3.0 + q.seed * 20.0), 0.35 * sin(s * 5.0 + q.seed * 9.0) * (1.0 - rest), sin(s * 3.0 + q.seed * 20.0));
		vec3 still = vec3(cos(q.seed * 50.0), 0.0, sin(q.seed * 50.0));
		along = normalize(mix(along, mix(rock, still, rest), smoothstep(0.0, 0.3, s)) + vec3(0.0001));
		roll = mix(roll, 0.0, rest);
		grow *= 1.0 - smoothstep(1.2 + q.seed * 0.7, 1.7 + q.seed * 0.7, s);
	} else if (s > 0.0) {
		// Home: it goes into the figure that forms there.
		grow *= 1.0 - smoothstep(0.24, 0.32, s - q.high * 0.1 - q.seed * 0.05);
	}
	float leave = 0.05 + q.high * 0.38 + q.seed * 0.07;
	grow *= smoothstep(leave - 0.06, leave + 0.03, t) * left;

	vec3 x = cross(along, face);
	x = length(x) > 0.05 ? normalize(x) : normalize(cross(along, vec3(0.31, 0.2, 0.93)));
	vec3 z = cross(x, along);
	float cr = cos(roll);
	float sr = sin(roll);
	vec3 xr = x * cr + z * sr;
	vec3 zr = z * cr - x * sr;
	// Fast, it stretches: a streak rather than a dot.
	float rush = clamp((pace - 9.0) / 28.0, 0.0, 1.0) * (1.0 - kb);
	vec3 v = VERTEX * size * grow * vec3(wide * (1.0 - 0.25 * rush), 1.0 + 0.6 * rush, 1.0 - 0.6 * rest);
	vec3 world = pos + xr * v.x + along * v.y + zr * v.z;
	v_n = normalize(xr * NORMAL.x + along * NORMAL.y + zr * NORMAL.z);
	at = UV;
	kind = fract(q.seed * 7.3);
	// Two edges in five glow in the wind; in the flower all take fire as it comes to rest.
	fire = max(max(step(0.58, fract(q.seed * 13.7)), rush), smoothstep(t_slow - 0.1, t_turn, t));
	heat = max(rush * 0.3, turn * (1.0 - step(0.5, q.settle)) * 0.8);
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(v_n);
	if (!FRONT_FACING) {
		n = -n;
	}
	float d = dot(n, normalize(vec3(-0.35, 0.8, 0.45)));
	float lit = smoothstep(-0.1, 0.05, d) * 0.4 + smoothstep(0.55, 0.65, d) * 0.6;
	// One in four is wine red, the others black with a red sheen.
	float red = step(0.76, kind);
	vec3 col = ink.rgb * (0.55 + 0.75 * lit);
	col = mix(col, wine.rgb, clamp(red * (0.4 + 0.6 * lit) + (1.0 - red) * (lit * 0.12 + at.y * at.y * 0.2) + heart * (0.95 - 0.8 * at.y), 0.0, 1.0));
	// The edge: one side ground like a blade, a glowing line; the other a hair.
	float w = max(fwidth(at.x), 0.001);
	float keen = 1.0 - smoothstep(0.1, 0.1 + w * 1.3, at.x - w * 0.5);
	float hair = 1.0 - smoothstep(0.03, 0.03 + w * 1.3, 1.0 - at.x);
	vec3 glow = fire < 0.99 ? mix(wine.rgb, blood.rgb, fire) : mix(blood.rgb, hot.rgb, clamp(smoothstep(0.55, 1.0, at.y) * 0.5 + heat * 0.6, 0.0, 1.0));
	col = mix(col, mix(wine.rgb, blood.rgb * 0.75, fire), hair * 0.8);
	ALBEDO = mix(col, glow, keen);
}
