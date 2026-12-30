shader_type spatial;
// The two moons of ระบำเสี้ยวจันทร์ (combat/chatur_ult/_crescent_dance.gd), deep night with seas of
// silver and a rim of gold. The first waxes behind the caster's back and parts along eight
// curved seams, a piece gone with every blade that leaves; the last fills in from its rim as
// the blades click home round it, hangs over her head and drops flat. (From there on it lies
// on the ground: crescent_seal.gdshader.) One card, UV 0..1, the disc's edge at 0.6 of it.
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "crescent_dance.gdshaderinc"
#include "crescent_face.gdshaderinc"
const float EDGE_AT = 0.6;
varying float height;	// over the ground

void vertex() {
	if (clock > beat.z) {
		vec3 c;
		vec3 e1;
		vec3 down;
		wheel(clock, c, e1, down);
		VERTEX = c - cross(down, e1) * 0.06 + (e1 * VERTEX.x - down * VERTEX.y) * great / EDGE_AT;
	} else {
		vec3 e1 = normalize(cross(vec3(0.0, 1.0, 0.0), eye));
		vec3 e2 = cross(eye, e1);
		float size = (smoothstep(-lead, -lead * 0.72, clock) * 0.3 + 0.7) * DISC / EDGE_AT;
		VERTEX = moon_at(clock) - eye * 0.12 + (e1 * VERTEX.x + e2 * VERTEX.y) * size;
	}
	height = VERTEX.y;
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) / EDGE_AT;
	p.y = -p.y;
	float r = length(p);
	float px = max(fwidth(r), 0.002);
	float disc = 1.0 - smoothstep(1.0 - px, 1.0 + px, r);
	bool last = clock > beat.z;
	vec3 col = moon_face(p, px);
	float body;
	float glow;	// how much of its aura is up
	float on;
	float flash = 0.0;
	if (last) {
		// The night pours in from the rim, a thread of gold before it.
		float in_ = 1.02 * (1.0 - smoothstep(home_at(0.0), beat.w + 0.06, clock));
		body = smoothstep(in_ - px, in_ + px, r);
		col = mix(col, MOON_GOLD * 1.2, (1.0 - smoothstep(0.0, 0.05 + px, r - in_)) * step(0.01, in_));
		on = 1.0;
		glow = smoothstep(home_at(0.0), beat.w, clock);
		// The last blade home: one ring of gold runs round it.
		float since = clock - beat.w;
		flash = step(0.0, since) * exp(-since * 5.0) * (1.0 - smoothstep(0.0, 0.05 + px, abs(r - 1.03 - 1.1 * since)));
	} else {
		float wax = smoothstep(-lead, -lead * 0.56, clock);
		// The terminator: from the thin first crescent to the full disc.
		float edge = sqrt(max(1.0 - p.y * p.y, 0.0)) * cos(wax * 3.1416);
		float lit = smoothstep(edge - 0.03, edge + 0.03, p.x);
		// Eight curved pieces: a wheel of crescents.
		float ring = (atan(p.y, p.x) + r * 1.1 + clock * 0.5) / FULL * 8.0;
		float piece = floor(mod(ring, 8.0));
		float seam = abs(fract(ring) - 0.5) * 2.0;
		float go = leaves(piece);
		float cracked = smoothstep(-lead * 0.62, -lead * 0.5, clock);
		body = (1.0 - smoothstep(go - 0.02, go + 0.16, clock)) * mix(0.55, 1.0, lit);
		col = mix(NIGHT_DEEP, col, lit);
		col = mix(col, MOON_GOLD, smoothstep(1.0 - 10.0 * px, 1.0, seam) * step(0.12, r) * cracked);
		on = smoothstep(-lead, -lead * 0.9, clock);
		glow = cracked * (1.0 - smoothstep(leaves(3.0), leaves(7.0), clock));
	}
	// The rim: a hoop of gold between two threads of night, a gleam running round it.
	float hoop = smoothstep(0.945 - px, 0.945 + px, r);
	float gleam = pow(0.5 + 0.5 * cos(atan(p.y, p.x) * 2.0 - clock * 5.0), 6.0);
	vec3 gold = mix(MOON_GOLD * vec3(0.72, 0.6, 0.5), MOON_GOLD, smoothstep(0.0, 0.03, r - 0.955)) + vec3(0.6, 0.5, 0.35) * gleam;
	col = mix(col, NIGHT_DEEP, 1.0 - smoothstep(0.0, 0.012 + px, abs(r - 0.94)));
	col = mix(col, gold, hoop);
	body *= disc * on;
	// The aura: night round it, to hold it against a bright field, then two hairs of gold.
	float out_ = clamp((r - 1.0) / (1.0 / EDGE_AT - 1.0), 0.0, 1.0);
	// (It dies away above the ground, which would cut it off in a line.)
	glow *= max(smoothstep(0.0, 0.9, height), last ? smoothstep(fall.x, fall.y, clock) : 0.0);
	float dusk = pow(1.0 - out_, 1.7) * 0.72 * (1.0 - disc) * glow * on;
	float hair = max(1.0 - smoothstep(0.004, 0.012 + px, abs(r - 1.1)), (1.0 - smoothstep(0.002, 0.008 + px, abs(r - 1.2))) * 0.6) * glow * on;
	vec3 round_ = mix(vec3(0.03, 0.07, 0.36), vec3(0.12, 0.28, 0.9), out_);
	vec3 light = MOON_GOLD * max(hair * 0.9, flash);
	float a = max(body, dusk);
	ALBEDO = (col * body + round_ * dusk * (1.0 - body) + light * (1.0 - body)) * fade;
	ALPHA = clamp(max(a, max(hair, flash) * 0.8), 0.0, 1.0) * fade;
}
