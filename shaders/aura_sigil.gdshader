shader_type spatial;
// Aura look 1 · วงจักรเทพ (AuraLook): fine line work of light in the class's colours.
//   kind 0  the circle on the ground: rings, a rune band, a star and the class's motifs
//   kind 1  a great wheel standing behind the hero (from +13)
//   kind 2  the class's motifs rising round the hero
//   kind 3  the weapon's threaded rune rings (UV across, UV2.x a seed)
//   kind 4  a glint at the weapon's point
//   kind 6  the seal behind the weapon's head, always turned to the camera
//   kind 5  a pair of light wings, feather by feather in line work, behind the real pair
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"
#include "res://shaders/aura_look.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform vec4 second : source_color = vec4(1.0, 0.9, 0.6, 1.0);
uniform float level = 1.0;
uniform float motif = 0.0;
uniform float points = 8.0;
uniform float energy = 1.0;

varying flat float v_kind;
varying vec2 v_p;
varying flat float v_seed;
varying float v_fade;

void vertex() {
	v_kind = floor(COLOR.r * 8.0 + 0.5);
	v_seed = COLOR.g;
	v_fade = 1.0;
	v_p = (UV - 0.5) * UV2;
	if (v_kind < 0.5) {
		POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	} else if (v_kind < 1.5) {
		v_p.y = -v_p.y;
		vec2 off = (UV - 0.5) * UV2;
		v_p = off;
		POSITION = l_behind(PROJECTION_MATRIX, g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.0, true), 1.9);
	} else if (v_kind < 2.5) {
		float u = fract(TIME * 0.13 + v_seed);
		float a = v_seed * TAU * 5.0 + TIME * 0.35;
		float r = 0.98 - 0.16 * u;
		vec3 at = vec3(sin(a) * r, 0.1 + u * 2.3, cos(a) * r);
		v_fade = smoothstep(0.0, 0.15, u) * smoothstep(1.0, 0.7, u) * g_face_guard(MODEL_MATRIX, INV_VIEW_MATRIX, at);
		vec2 off = (UV - 0.5) * UV2.x;
		v_p = (UV - 0.5) * 2.4;
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, at, off, 0.0, false), 1.0);
	} else if (v_kind < 3.5) {
		v_p = (UV - 0.5) * 2.0;
		POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	} else if (v_kind < 4.5) {
		v_p = (UV - 0.5) * 2.0;
		vec2 off = (UV - 0.5) * UV2.x * (0.8 + 0.4 * sin(TIME * 2.1 + v_seed * 9.0));
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, -0.08, false), 1.0);
	} else if (v_kind > 5.5) {
		v_p = (UV - 0.5) * 2.0;
		vec2 off = (UV - 0.5) * UV2;
		POSITION = l_behind(PROJECTION_MATRIX, g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.0, false), 0.3);
	} else {
		POSITION = l_behind(PROJECTION_MATRIX, (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, 1.8);
	}
}

float star_lines(vec2 p, float r, float n, float skip) {
	float d = 10.0;
	for (int i = 0; i < 9; i++) {
		if (float(i) >= n) {
			break;
		}
		float a = TAU * float(i) / n;
		float b = TAU * (float(i) + skip) / n;
		d = min(d, l_seg(p, vec2(sin(a), cos(a)) * r, vec2(sin(b), cos(b)) * r));
	}
	return d;
}

// Motifs standing on a ring of radius [r], [n] of them, [s] big.
float motif_ring(vec2 p, float r, float n, float s) {
	float a = atan(p.x, p.y);
	float k = floor(a / TAU * n + 0.5);
	vec2 q = l_rot(k / n * TAU) * p;
	return l_motif((q - vec2(0.0, r)) / s, motif) * s;
}

void fragment() {
	float t = TIME;
	vec3 pale = mix(second.rgb, vec3(1.0), 0.42);
	vec3 deep = color.rgb * color.rgb * 0.45;
	vec3 col = vec3(0.0);
	float alpha = 0.0;
	if (v_kind < 0.5) {
		vec2 p = v_p;
		float r = length(p);
		float a = atan(p.x, p.y);
		vec2 q = l_rot(t * 0.12) * p;
		vec2 q2 = l_rot(-t * 0.2) * p;
		float lines = l_line(r - 1.16, 0.014) + l_line(r - 1.1, 0.005) + l_line(r - 0.88, 0.009);
		float ar = atan(q.x, q.y);
		lines += l_runes(ar / TAU * 30.0 + 15.0, (r - 0.99) / 0.075, 1.0) * step(abs(r - 0.99), 0.09);
		float star = min(star_lines(q2, 0.88, points, floor(points * 0.38)), 10.0);
		float star_l = l_line(star, 0.008) * step(r, 0.885);
		float m = l_fill(motif_ring(q, 1.31, points, 0.12)) * step(0.2, level);
		float ticks = l_line(abs(fract(a / TAU * 60.0) - 0.5) - 0.5, 0.06) * step(1.1, r) * step(r, 1.16);
		float core = clamp(lines + ticks * 0.6, 0.0, 1.0);
		float glow = exp(-abs(r - 1.13) * 16.0) * 0.55 + exp(-abs(r - 0.88) * 18.0) * 0.3;
		float disc = smoothstep(1.2, 1.12, r) * (0.34 + 0.16 * smoothstep(0.3, 1.1, r));
		float pulse = pow(0.5 + 0.5 * sin(r * 5.0 - t * 2.2), 6.0) * smoothstep(1.2, 0.4, r) * 0.22;
		col = deep * disc + color.rgb * (glow + pulse);
		alpha = disc * 0.75 + glow * 0.45 + pulse * 0.3;
		col = mix(col, pale, core);
		alpha = mix(alpha, 1.0, core);
		float sm = clamp(star_l * 0.85 + m, 0.0, 1.0);
		col = mix(col, mix(second.rgb, vec3(1.0), 0.35), sm);
		alpha = mix(alpha, 1.0, sm);
	} else if (v_kind < 1.5) {
		vec2 p = v_p;
		float r = length(p);
		vec2 q = l_rot(t * 0.1) * p;
		vec2 q2 = l_rot(-t * 0.16) * p;
		float ar = atan(q2.x, q2.y);
		float lines = l_line(r - 1.18, 0.016) + l_line(r - 1.1, 0.005) + l_line(r - 0.9, 0.01);
		lines += l_runes(ar / TAU * 28.0 + 14.0, (r - 1.0) / 0.075, 5.0) * step(abs(r - 1.0), 0.09);
		// Long and short blades standing out of the wheel like a crown of light.
		float n = points * 2.0;
		float k = floor(atan(q.x, q.y) / TAU * n + 0.5);
		vec2 b = l_rot(k / n * TAU) * q;
		float long_one = step(0.5, fract(k * 0.5 + 0.25));
		float len = mix(0.16, 0.34, long_one);
		float blade = l_blade(b - vec2(0.0, 1.21), len, mix(0.05, 0.075, long_one), 0.7);
		float blade_l = l_line(blade, 0.007) + l_fill(blade + 0.03) * 0.75;
		float m = l_fill(motif_ring(q, 1.21 + 0.45, points, 0.085));
		float glow = exp(-abs(r - 1.14) * 9.0) * 0.5;
		float rays = pow(0.5 + 0.5 * sin(atan(p.x, p.y) * points * 2.0 + t * 0.2), 8.0) * smoothstep(1.75, 1.2, r) * step(1.18, r) * 0.22;
		col = color.rgb * (glow + rays);
		alpha = (glow + rays) * 0.55;
		float core = clamp(lines, 0.0, 1.0);
		col = mix(col, pale, core);
		alpha = mix(alpha, 1.0, core);
		float g2 = clamp(blade_l + m, 0.0, 1.0);
		col = mix(col, mix(second.rgb, vec3(1.0), 0.3), g2);
		alpha = mix(alpha, 1.0, g2);
		float on = smoothstep(0.55, 0.62, level) * (0.8 + 0.2 * level);
		col *= on;
		alpha *= on;
	} else if (v_kind < 2.5) {
		float d = l_motif(l_rot(sin(t * 1.3 + v_seed * 20.0) * 0.5) * v_p, motif);
		float f = l_fill(d);
		float halo = exp(-max(d, 0.0) * 4.5) * 0.35 * smoothstep(1.2, 0.7, length(v_p));
		col = mix(color.rgb * halo, mix(second.rgb, vec3(1.0), 0.45), f);
		alpha = mix(halo * 0.5, 1.0, f);
		float on = v_fade * step(v_seed, 0.2 + 0.8 * level);
		col *= on;
		alpha *= on;
	} else if (v_kind < 3.5) {
		vec2 p = l_rot(t * (v_seed > 0.5 ? 0.9 : -0.7)) * v_p;
		float r = length(p);
		float lines = l_line(r - 0.93, 0.03) + l_line(r - 0.62, 0.018);
		lines += l_runes(atan(p.x, p.y) / TAU * 14.0 + 7.0, (r - 0.78) / 0.12, v_seed * 9.0) * step(abs(r - 0.78), 0.13);
		float glow = exp(-abs(r - 0.85) * 9.0) * 0.5 * smoothstep(1.0, 0.94, r);
		float core = clamp(lines, 0.0, 1.0);
		col = mix(color.rgb * glow, pale, core);
		alpha = mix(glow * 0.5, 0.97, core);
		float on = step(v_seed * 0.9, level + 0.05);
		col *= on;
		alpha *= on;
	} else if (v_kind < 4.5) {
		float g = l_glint(v_p) * smoothstep(1.0, 0.6, length(v_p));
		col = mix(second.rgb, vec3(1.0), 0.6) * g;
		alpha = clamp(g * 0.7, 0.0, 1.0);
	} else if (v_kind > 5.5) {
		vec2 p = l_rot(-t * 0.5) * v_p;
		vec2 q = l_rot(t * 0.8) * v_p;
		float r = length(p);
		float lines = l_line(r - 0.72, 0.022) + l_line(r - 0.5, 0.014) + l_runes(atan(p.x, p.y) / TAU * 18.0 + 9.0, (r - 0.61) / 0.075, 2.0) * step(abs(r - 0.61), 0.09);
		float st = l_line(star_lines(q, 0.5, points, floor(points * 0.38)), 0.012) * step(r, 0.51);
		float m = l_fill(motif_ring(q, 0.86, points, 0.1));
		float glow = exp(-abs(r - 0.6) * 5.0) * 0.6 * smoothstep(1.0, 0.8, r);
		float core = clamp(lines + st * 0.8, 0.0, 1.0);
		col = mix(color.rgb * glow, pale, core);
		alpha = mix(glow * 0.5, 1.0, core);
		col = mix(col, mix(second.rgb, vec3(1.0), 0.3), m);
		alpha = mix(alpha, 1.0, m);
	} else {
		// Light wings: feathers fanned from the shoulder, drawn as outlines with a midrib.
		vec2 p = v_p;
		p.x = abs(p.x) - 0.12;
		float best = 0.0;
		float fill = 0.0;
		for (int row = 0; row < 2; row++) {
			float n = row == 0 ? 9.0 : 7.0;
			float reach = row == 0 ? 1.62 : 0.98;
			float r = length(p);
			float a = atan(p.x, p.y);
			// 0 the top feather (24 deg off the vertical), 1 the lowest (150 deg).
			float u = (a - 0.42) / 2.2 * (n - 1.0);
			for (int s = -1; s < 2; s++) {
				float k = clamp(floor(u + 0.5) + float(s), 0.0, n - 1.0);
				float ka = 0.42 + 2.2 * k / (n - 1.0) + sin(t * 1.2) * 0.02;
				float len = reach * (1.0 - 0.5 * pow(k / (n - 1.0), 1.3));
				vec2 q = l_rot(ka) * p;
				q.x += 0.12 * q.y * q.y;
				float d = l_blade(q - vec2(0.0, 0.16), len - 0.16, 0.1, 1.25);
				best = max(best, l_line(d, 0.008) + l_line(q.x, 0.003) * step(d, 0.0) * 0.6);
				fill = max(fill, l_fill(d) * (0.25 + 0.75 * q.y / len));
			}
		}
		float run = pow(0.5 + 0.5 * sin(length(p) * 4.0 - t * 2.6), 5.0);
		col = color.rgb * fill * (0.42 + 0.4 * run);
		alpha = fill * (0.3 + 0.16 * run);
		best = clamp(best, 0.0, 1.0);
		col = mix(col, mix(pale, vec3(1.0), run * 0.6), best);
		alpha = mix(alpha, 0.95, best);
		float on = 0.55 + 0.45 * level;
		col *= on;
		alpha *= on;
	}
	ALBEDO = col * energy;
	ALPHA = clamp(alpha * energy, 0.0, 1.0);
}
