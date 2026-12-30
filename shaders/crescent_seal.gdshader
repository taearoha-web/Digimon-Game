shader_type spatial;
// The ground under the last moon of ระบำเสี้ยวจันทร์ (combat/chatur_ult/_crescent_dance.gd): it
// darkens as the moon gathers overhead, the moon falls flat on it, spreads and cracks in eight,
// and a wall of dark blue runs out as far as the last cut goes. One card on the ground,
// VERTEX -1..1.
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
#include "crescent_dance.gdshaderinc"
#include "crescent_face.gdshaderinc"
varying vec2 at;

void vertex() {
	vec3 e1 = normalize(cross(vec3(0.0, 1.0, 0.0), eye));
	vec3 down = cross(e1, vec3(0.0, 1.0, 0.0));
	at = vec2(VERTEX.x, VERTEX.y) * (reach + 1.0);
	// (A little towards the camera: the inlaid courts of the maps are a few steps high.)
	VERTEX = e1 * at.x - down * at.y + vec3(0.0, 0.1, 0.0) + eye * 0.24;
}

void fragment() {
	float r = length(at);
	float px = max(fwidth(r), 0.005);
	float t = clock - fall.y;
	float ang = atan(at.y, at.x);
	// Dusk: broad and soft, then the moon's own shadow drawing together under it.
	float dusk = smoothstep(beat.z, beat.w, clock) * (1.0 - smoothstep(0.15, 0.95, t));
	float a = 0.52 * dusk * (1.0 - smoothstep(0.25, 1.0, r / (reach * 0.82)));
	float k = clamp((clock - fall.x) / (fall.y - fall.x), 0.0, 1.0);
	a = mix(a, 0.85, (1.0 - smoothstep(great * mix(0.7, 0.95, k), great * mix(1.5, 1.02, k), r)) * k * step(t, 0.0));
	vec3 col = vec3(0.015, 0.03, 0.14) * a;
	if (t > 0.0) {
		// The moon itself, on the ground.
		float big = great * (1.0 + 0.95 * (1.0 - exp(-t * 11.0)));
		vec2 p = at / big;
		float q = r / big;
		float qx = px / big;
		float lies = (1.0 - smoothstep(1.0 - qx, 1.0 + qx, q)) * (1.0 - smoothstep(0.75, 1.5, t));
		vec3 face = moon_face(p, qx);
		float hoop = smoothstep(0.945 - qx, 0.945 + qx, q);
		face = mix(face, MOON_GOLD, hoop);
		// Eight seams break open from the middle, jagged, with gold in them.
		float slice = floor(ang / FULL * 8.0);
		float jag = abs(fract(q * 2.3 + slice * 0.37) - 0.5) * 0.9 + abs(fract(q * 6.1 + slice * 0.71) - 0.5) * 0.3 - 0.3;
		float seam = abs((fract(ang / FULL * 8.0) - 0.5) * FULL / 8.0 * q - jag * 0.12 * min(q * 3.0, 1.0));
		float open = smoothstep(0.0, 0.16, t) * 1.05;
		float wide = 0.03 * (1.0 - 0.75 * q) * step(q, open);
		float crack = (1.0 - smoothstep(wide, wide + 0.012 + qx, seam)) * step(0.001, wide);
		face = mix(face, NIGHT_DEEP * 0.6, crack);
		face = mix(face, MOON_GOLD * 1.25, (1.0 - smoothstep(wide * 0.25, wide * 0.25 + qx, seam)) * step(0.001, wide) * (1.0 - smoothstep(0.3, 1.0, t)));
		// Struck: the whole face rings with light once, blue, never white.
		face += vec3(0.05, 0.12, 0.4) * exp(-t * 9.0);
		lies *= 0.94;
		col = mix(col, face, lies);
		a = mix(a, 1.0, lies);
		// The wall: dark blue, a lip of gold before it, silver spray in it.
		float s = clamp(t / 0.5, 0.0, 1.0);
		float front = mix(great, reach + 0.4, 1.0 - pow(1.0 - s, 2.4));
		float thick = mix(2.6, 1.1, s);
		float behind = (front - r) / thick;
		float wall = smoothstep(0.0, px / thick * 2.0, behind) * pow(clamp(1.0 - behind, 0.0, 1.0), 0.8) * (1.0 - smoothstep(0.4, 0.78, t));
		float spray = 0.5 + 0.5 * sin(ang * 40.0 + 3.0 * sin(ang * 7.0) + r * 1.5);
		vec3 blue = mix(vec3(0.02, 0.05, 0.3), vec3(0.08, 0.2, 0.75), spray * (1.0 - behind));
		blue = mix(blue, SEA_SILVER, smoothstep(0.8, 1.0, spray) * smoothstep(0.65, 0.95, 1.0 - behind) * 0.8);
		blue = mix(blue, MOON_GOLD, 1.0 - smoothstep(0.1, 0.1 + px / thick * 2.0, behind));
		float wa = wall * 0.92;
		col = mix(col, blue, wa);
		a = mix(a, 1.0, wa);
	}
	if (a * fade < 0.004) discard;
	ALBEDO = col * fade;
	ALPHA = a * fade;
}
