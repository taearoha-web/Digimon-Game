shader_type spatial;
// The full moon of ระบำเสี้ยวจันทร์ (combat/chatur_ult/_crescent_dance.gd): behind the caster's
// back it waxes from new to full and parts along eight curved seams, a piece gone with every
// blade that leaves; at the end the blades lock into it over the head and it bursts softly.
// One card facing the camera, UV 0..1, the disc's edge at 0.6 of it.
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "crescent_dance.gdshaderinc"
uniform float burst = 8.35;
uniform vec4 night : source_color = vec4(0.07, 0.11, 0.32, 1.0);
uniform vec4 silver : source_color = vec4(0.9, 0.95, 1.0, 1.0);
uniform vec4 moonlight : source_color = vec4(0.5, 0.83, 1.0, 1.0);
const float EDGE_AT = 0.6;

void vertex() {
	vec3 e1 = normalize(cross(vec3(0.0, 1.0, 0.0), eye));
	vec3 e2 = cross(eye, e1);
	float size = clock > beat.z ? mix(0.8, 1.0, smoothstep(beat.w - 0.1, beat.w + 0.12, clock)) * (1.0 + 0.35 * smoothstep(burst, burst + 0.35, clock))
			: smoothstep(-lead, -lead * 0.72, clock) * 0.3 + 0.7;
	size *= DISC / EDGE_AT;
	VERTEX = moon_at(clock) - eye * 0.12 + (e1 * VERTEX.x + e2 * VERTEX.y) * size;
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) / EDGE_AT;
	p.y = -p.y;
	float r = length(p);
	float px = max(fwidth(r), 0.002);
	float disc = 1.0 - smoothstep(1.0 - px, 1.0 + px, r);
	bool last = clock > beat.z;
	float on;
	float whole;	// this piece of the disc is still (or already) in its place
	// Eight curved pieces: a wheel of crescents.
	float wheel = (atan(p.y, p.x) + r * 1.1 + clock * 0.5) / FULL * 8.0;
	float piece = floor(mod(wheel, 8.0));
	float seam = abs(fract(wheel) - 0.5) * 2.0;
	float line_ = smoothstep(1.0 - 10.0 * px, 1.0, seam) * step(0.12, r);
	float lit = 1.0;
	float cracked;
	if (last) {
		float dock = beat.w - 0.14 + 0.025 * piece;
		whole = smoothstep(dock, dock + 0.1, clock);
		cracked = 1.0 - smoothstep(beat.w, beat.w + 0.3, clock);
		on = 1.0 - smoothstep(burst, burst + 0.35, clock);
	} else {
		float wax = smoothstep(-lead, -lead * 0.56, clock);
		// The terminator: from the thin first crescent to the full disc.
		float edge = sqrt(max(1.0 - p.y * p.y, 0.0)) * cos(wax * 3.1416);
		lit = smoothstep(edge - 0.03, edge + 0.03, p.x);
		float go = leaves(piece);
		whole = 1.0 - smoothstep(go - 0.02, go + 0.16, clock);
		cracked = smoothstep(-lead * 0.62, -lead * 0.5, clock);
		on = smoothstep(-lead, -lead * 0.9, clock);
	}
	// Seas of dust to one side, a few bright craters, a clear limb.
	vec2 q = p + 0.05 * vec2(sin(p.y * 9.0 + 1.0), sin(p.x * 8.0));
	float sea = 1.0 - smoothstep(0.86, 1.02, length((q - vec2(-0.36, 0.3)) * vec2(2.6, 3.0)));
	sea = max(sea, 1.0 - smoothstep(0.84, 1.02, length((q - vec2(-0.5, -0.14)) * vec2(3.4, 2.5))));
	sea = max(sea, 1.0 - smoothstep(0.82, 1.02, length((q - vec2(0.06, 0.52)) * vec2(3.6, 5.0))));
	sea = max(sea, (1.0 - smoothstep(0.82, 1.02, length((q - vec2(-0.12, -0.52)) * vec2(3.6, 5.6)))) * 0.8);
	float pit = 1.0 - smoothstep(0.02, 0.05, abs(length(p - vec2(0.38, -0.5)) - 0.11));
	pit = max(pit, 1.0 - smoothstep(0.015, 0.045, abs(length(p - vec2(0.5, 0.18)) - 0.075)));
	pit = max(pit, 1.0 - smoothstep(0.015, 0.045, abs(length(p - vec2(0.22, -0.08)) - 0.05)));
	vec3 col = mix(silver.rgb, vec3(0.62, 0.77, 1.0), sea * 0.75);
	col = mix(col, vec3(0.72, 0.83, 1.0), pit * 0.55);
	col = mix(col, vec3(0.7, 0.84, 1.0), smoothstep(0.55, 1.0, r) * 0.35);
	col = mix(col, vec3(1.0), smoothstep(0.9, 0.94, r)) * 1.3;
	col = mix(night.rgb, col, lit);
	col = mix(col, mix(night.rgb * 1.4, vec3(1.0), last ? 0.8 : 0.0), line_ * cracked);
	float body = disc * whole * mix(0.5, 1.0, lit) * on;
	// The halo: a soft breath and one thin ring.
	float full_ = last ? smoothstep(beat.w - 0.1, beat.w + 0.15, clock) : smoothstep(-lead * 0.62, -lead * 0.5, clock) * (1.0 - smoothstep(leaves(3.0), leaves(7.0), clock));
	float glow = pow(max(1.0 - (r - 1.0) / (1.0 / EDGE_AT - 1.0), 0.0), 2.2) * step(1.0 - px, r) * 0.8;
	glow += (1.0 - smoothstep(0.0, 0.02 + px, abs(r - 1.22))) * 0.35;
	glow *= full_ * on;
	// A hem of night holds the disc against a bright field.
	float hem = (1.0 - smoothstep(0.0, 0.03 + px, abs(r - 1.02))) * on * (last ? smoothstep(beat.w, beat.w + 0.15, clock) : cracked * (1.0 - smoothstep(leaves(0.0), leaves(2.0), clock)));
	col = mix(col, night.rgb * 1.6, hem);
	body = max(body, hem * 0.8);
	ALBEDO = col * body + moonlight.rgb * glow * (1.0 - disc);
	ALPHA = clamp(body + glow * 0.25 * (1.0 - disc), 0.0, 1.0);
	ALBEDO *= fade;
	ALPHA *= fade;
}
