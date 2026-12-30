shader_type spatial;
// What the war god's blows write on the ground (_war_god_fx.gd): a fan or a disc of radius
// 1 lying flat, UV = its place (-1..1, forward is +y). Each runs out from the giant's feet
// and dies behind its front. kind: 0 fire, 1 ice, 2 lightning, 3 light (one thrust each);
// 4 the stamp's gold ring, 5 the four elements bursting, 6 light drawn in to the centre.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://shaders/war_god_element.gdshaderinc"
uniform int kind = 0;
uniform float age = 0.0;
uniform float life = 1.0;
uniform float fade = 1.0;
uniform float seed = 0.0;
// Half the fan's angle (radians); 3.2 a whole disc.
uniform float arc = 1.05;
// Metres its radius stands for (the size of cells and cracks).
uniform float span = 9.0;

// Cells: x = distance to the nearest border, yz = the cell's middle.
vec3 cells(vec2 p) {
	vec2 g = floor(p);
	vec2 f = fract(p);
	vec2 best = vec2(0.0);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 o = vec2(float(x), float(y));
			vec2 c = o + vec2(hash(g + o + seed), hash(g + o + seed + 17.3)) * 0.8 + 0.1;
			float d = length(c - f);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				best = g + c;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return vec3(d2 - d1, best);
}

void fragment() {
	vec2 p = UV;
	float r = length(p);
	float a = atan(p.x, p.y);
	float k = clamp(age / max(life, 0.001), 0.0, 1.0);
	float run = min(k * 2.8, 1.0);
	float front = 1.0 - (1.0 - run) * (1.0 - run);
	float behind = front - r;
	float whole = arc > 3.0 ? 1.0 : 1.0 - smoothstep(arc - 0.07, arc, abs(a) + (noise(vec2(r * 9.0, seed)) - 0.5) * 0.16);
	float inside = step(r, front) * whole;
	float al = 0.0;
	vec3 col = vec3(0.0);
	if (kind == 0) {
		float n = noise(vec2(a * 9.0 + seed, r * 5.0 - age * 7.0)) * 0.6 + noise(vec2(a * 21.0, r * 11.0 - age * 12.0 + seed)) * 0.4;
		float body = n * 0.9 + 0.56 - max(behind, 0.0) * 0.5 - k * 1.05 + smoothstep(0.1, 0.0, behind) * 0.35;
		al = smoothstep(0.42, 0.47, body) * inside * smoothstep(0.06, 0.16, r);
		col = el_ramp(0, clamp((body - 0.42) * 1.9, 0.0, 1.0));
		// The scorch it leaves.
		float burnt = inside * (1.0 - smoothstep(0.55, 1.0, k)) * smoothstep(0.1, 0.3, r) * 0.42 * smoothstep(0.42, 0.56, n);
		col = mix(vec3(0.5, 0.1, 0.02), col, al);
		al = max(al * 0.95, burnt);
	} else if (kind == 1) {
		vec3 c = cells(p * span * 0.62);
		vec2 m = c.yz / (span * 0.62);
		float mr = length(m);
		float ma = abs(atan(m.x, m.y));
		// A cell freezes at once as the front reaches it, and goes at once.
		float on = step(mr, front) * step(ma, arc) * step(0.09, mr) * step(k, 0.62 + 0.36 * hash(m * 31.0));
		float tone = hash(m * 77.0 + 3.0);
		float line = 1.0 - smoothstep(0.03, 0.09, c.x);
		col = mix(vec3(0.06, 0.42, 0.86), vec3(0.42, 0.85, 1.0), tone);
		col = mix(col, vec3(0.93, 1.0, 1.0), max(line, smoothstep(0.16, 0.0, front - mr) * (1.0 - k)));
		al = on * mix(0.62, 0.95, line);
	} else if (kind == 2) {
		float beat = floor(age * 16.0);
		float hot = 0.0;
		float glow = 0.0;
		for (int i = 0; i < 5; i++) {
			float fi = float(i);
			float a0 = (fi - 2.0) / 2.2 * arc;
			float s = r * 9.0;
			float i0 = floor(s);
			float jag = mix(hash(vec2(i0, fi * 7.0 + beat + seed)), hash(vec2(i0 + 1.0, fi * 7.0 + beat + seed)), fract(s)) - 0.5;
			float d = abs(a - a0 - jag * 0.34) * r;
			// A twig off each.
			float jag2 = mix(hash(vec2(i0, fi * 3.0 + beat + 5.0)), hash(vec2(i0 + 1.0, fi * 3.0 + beat + 5.0)), fract(s)) - 0.5;
			float d2 = abs(a - a0 - 0.12 * sign(jag2) - (r - 0.4) * 0.6 * sign(jag2) - jag2 * 0.2) * r + step(r, 0.42) + step(0.82, r);
			float w = 0.034 * (1.15 - r * 0.6);
			hot = max(hot, max(1.0 - smoothstep(w * 0.5, w, d), 1.0 - smoothstep(w * 0.25, w * 0.6, d2)));
			glow = max(glow, max(1.0 - smoothstep(w, w * 2.2, d), 1.0 - smoothstep(w * 0.6, w * 1.4, d2)));
		}
		float live = inside * smoothstep(0.05, 0.12, r) * step(0.25, hash(vec2(beat, seed + 2.0)) + step(k, 0.5));
		float haze = inside * (0.16 - k * 0.16) * smoothstep(0.0, 0.3, r) * (0.6 + 0.6 * noise(p * 7.0 + beat));
		col = mix(vec3(0.42, 0.2, 1.0), mix(vec3(0.44, 0.12, 1.0), vec3(1.0, 0.97, 1.0), hot), glow);
		al = max(glow * live * (1.0 - smoothstep(0.6, 1.0, k)), haze);
	} else if (kind == 3) {
		// Seven lances of light: long clean blades that fly out and thin away.
		float hot = 0.0;
		float body = 0.0;
		for (int i = 0; i < 7; i++) {
			float a0 = (float(i) - 3.0) / 3.25 * arc;
			float late = abs(float(i) - 3.0) * 0.045;
			float tip = 1.0 - pow(1.0 - clamp((k - late) * 3.0, 0.0, 1.0), 2.0);
			tip *= 1.0 - abs(float(i) - 3.0) * 0.035;
			float tail = smoothstep(0.25, 0.95, k) * tip;
			float along = clamp((r - tail) / max(tip - tail, 0.02), 0.0, 1.0);
			float w = 0.075 * smoothstep(0.0, 0.7, along) * smoothstep(1.0, 0.72, along) * (1.0 - k * 0.5);
			float d = abs(a - a0) * r;
			float on = step(tail, r) * step(r, tip);
			body = max(body, (1.0 - smoothstep(w * 0.86, w, d)) * on);
			hot = max(hot, (1.0 - smoothstep(w * 0.35, w * 0.5, d)) * on);
		}
		float ring = (1.0 - smoothstep(0.012, 0.03, abs(behind))) * whole * (1.0 - smoothstep(0.2, 0.4, k));
		float wash = inside * 0.22 * (1.0 - smoothstep(0.2, 0.8, k));
		col = mix(vec3(1.0, 0.72, 0.14), vec3(1.0, 0.99, 0.88), hot);
		al = max(max(body, ring), wash);
	} else if (kind == 4) {
		// The stamp: petals of gold thrown off a ring, cracks full of light.
		float petal = abs(fract(a / 6.2832 * 16.0) - 0.5) * 2.0;
		float lip = front * (0.9 + 0.1 * (1.0 - petal * petal));
		float band = step(r, lip) * smoothstep(lip - 0.2 * (1.0 - k * 0.8), lip - 0.17 * (1.0 - k * 0.8), r);
		float line = 1.0 - smoothstep(0.006, 0.016, abs(r - lip));
		float line2 = 1.0 - smoothstep(0.004, 0.012, abs(r - lip * 0.74));
		vec3 c = cells(p * span * 0.42);
		float crack = (1.0 - smoothstep(0.015, 0.06, c.x)) * step(r, front * 0.82) * step(0.3, noise(p * 6.0 + seed)) * (1.0 - smoothstep(0.35, 0.8, r));
		float cool = smoothstep(0.1, 0.8, k);
		col = mix(el_mid(4), el_core(4), max(line, line2 * 0.6));
		col = mix(col, mix(vec3(1.0, 0.8, 0.35), vec3(0.32, 0.08, 0.03), cool), crack * (1.0 - max(band, line)));
		al = max(max(band * 0.7, line), max(line2 * 0.8, crack * 0.9)) * (1.0 - smoothstep(0.45, 1.0, k));
	} else if (kind == 5) {
		// The four elements in one whirl: each a quarter of it, its edge torn like a flame.
		float turn = a / 6.2832 * 4.0 + r * 1.5 - age * 1.1;
		float n = noise(vec2(a * 4.0 + 9.0, r * 8.0 - age * 5.0)) * 0.6 + noise(vec2(a * 9.0, r * 17.0 - age * 9.0)) * 0.4;
		float t = turn + (n - 0.5) * 0.35;
		int e = int(mod(floor(t), 4.0));
		float seam = min(fract(t), 1.0 - fract(t));
		float body = n * 0.7 + 0.62 - max(behind, 0.0) * 0.62 - k * 1.05 + smoothstep(0.12, 0.0, behind) * 0.4;
		al = smoothstep(0.42, 0.47, body) * step(r, front);
		col = el_ramp(e, clamp((body - 0.4) * 1.6 + smoothstep(0.1, 0.02, seam) * 0.12, 0.0, 1.0));
		float ring = 1.0 - smoothstep(0.008, 0.024, abs(behind));
		col = mix(col, vec3(1.0, 0.98, 0.9), ring);
		al = max(al * 0.86, ring * (1.0 - smoothstep(0.25, 0.42, k)));
	} else {
		// Streaks running in to the middle, a ring closing.
		float n = hash(vec2(floor(a / 6.2832 * 46.0), seed));
		float lane = 1.0 - smoothstep(0.25, 0.42, abs(fract(a / 6.2832 * 46.0) - 0.5));
		float go = fract(n * 5.0 + age * (0.9 + n * 0.8));
		float at = 1.0 - go;
		float dash = step(at, r) * smoothstep(at + 0.24, at, r) * lane * step(0.35, n);
		float ring_at = 1.0 - fract(age * 0.9) * 0.9;
		float ring = (1.0 - smoothstep(0.005, 0.02, abs(r - ring_at))) * ring_at;
		int e = kind == 6 ? 4 : int(mod(floor(n * 40.0), 4.0));
		col = mix(el_mid(e), el_core(e), smoothstep(at + 0.1, at, r));
		al = max(dash * 0.9, ring * 0.7) * smoothstep(0.1, 0.25, r) * smoothstep(0.0, 0.1, k) * (1.0 - smoothstep(0.85, 1.0, k));
	}
	al *= fade;
	if (al < 0.01) {
		discard;
	}
	ALBEDO = col;
	ALPHA = clamp(al, 0.0, 1.0);
}
