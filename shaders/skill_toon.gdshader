shader_type spatial;
// The toon face of the procedural light cards (god_glow.gdshaderinc): the same modes,
// uniforms and swarm motion, painted instead of added. Every shape gets a solid body in
// the palette's own colours, a hot heart and a dark ink edge (c_edge, deepened), so it
// holds its hue over a sunlit field and at night. Used by the mechanic, lunar and
// gunslinger regular skills (combat/*_skill_art.gd), in a card, a column or a MultiMesh swarm.
//  30 comic burst (an extra mode): a spiky star of p1 points that pops and hollows out
//  31 crescent slash: a painted sickle sweep that is drawn round the card (p1: the turn it
//     covers in radians, p2: its thickness)
//  32 moon halo: two calm bands of moonlight round a globe that fills the card's middle
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;

// body: how much of the shape is there (0..1), hot: how close to its heart, cut: where the
// silhouette ends, edge: how much of the body the ink takes.
vec4 toon(vec3 ink, vec3 mid, vec3 core, float body, float hot, float cut, float edge) {
	float shape = smoothstep(cut, cut + 0.06, body);
	vec3 c = mix(ink, mid, smoothstep(cut + edge, cut + edge + 0.05, body));
	c = mix(c, core, smoothstep(0.6, 0.72, hot) * step(cut + edge, body));
	return vec4(c, shape);
}

vec4 toon_face(int m, vec2 uv, float al, float h, float r, float a, float k, float t, float sd, vec2 p, bool card, vec3 core, vec3 mid, vec3 edge, float q1, float q2, vec3 col, float alpha) {
	vec3 ink = edge * 0.32;
	if (m == 4 || m == 7 || m == 8) {
		return vec4(col, alpha);
	}
	if (m == 0) {
		return vec4(mix(mid, core, 0.25), min(alpha, 1.0) * 0.4);
	}
	if (m == 1) {
		vec4 c = toon(ink, mid, mix(mid, core, 0.6), h, h * 0.82, 0.14, 0.2);
		float out_k = 1.0 - smoothstep(0.55, 1.0, k);
		float wash = step(r, 0.95) * smoothstep(0.0, 0.5, al) * 0.16;
		return vec4(mix(mid, c.rgb, c.a), max(c.a, wash) * out_k);
	}
	if (m == 5) {
		float line = 1.0 - smoothstep(0.012, 0.02, abs(r - 0.95));
		float dark = 1.0 - smoothstep(0.03, 0.038, abs(r - 0.95));
		float dash = (1.0 - smoothstep(0.012, 0.018, abs(r - 0.87))) * step(0.5, fract(a / 6.2832 * max(q1, 1.0) + t * 0.04));
		vec3 c = mix(ink, mix(mid, core, 0.45), max(line, dash));
		return vec4(c, max(max(line, dash), dark * 0.85));
	}
	if (m == 9) {
		if (!card) {
			return vec4(mid, al * 0.45);
		}
		return toon(ink, mid, core, al, al, 0.16, 0.1);
	}
	if (m == 10) {
		return toon(ink, mid, core, al, h, 0.07, 0.1);
	}
	if (m == 17 || m == 18) {
		// The seal stands on its own painted disc: true radius, dark enough to carry its lines.
		float disc = 1.0 - smoothstep(0.95, 0.965, r);
		float lines = smoothstep(0.25, 0.6, al);
		float hem = smoothstep(0.9, 0.925, r) * disc;
		// Night-dark under every palette, so gold lines read as gold and not as mud.
		vec3 night = mix(vec3(0.075, 0.075, 0.2), vec3(0.24, 0.035, 0.09), step(edge.b, edge.r));
		vec3 base = mix(night, mix(edge, mid, 0.35), 0.16 + 0.24 * smoothstep(0.25, 0.95, r));
		// A seal that stands in the air (it writes itself faster) lets the fight show through.
		float solid = m == 17 && (q2 > 4.5 || q2 < 0.5) ? 0.2 : 0.74;
		vec3 c = mix(base, mix(mid, core, smoothstep(0.35, 0.75, h)), lines);
		c = mix(c, mix(mid, core, 0.55), hem * step(0.2, al + 0.25));
		float seen = m == 17 ? smoothstep(0.0, 0.08, k) : 1.0;
		return vec4(c, max(disc * solid * seen, lines * 0.98) );
	}
	if (m == 3) {
		float streaks = smoothstep(0.2, 0.3, al) * 0.26 + smoothstep(0.42, 0.5, al) * 0.26;
		return vec4(mix(mid, core, smoothstep(0.5, 0.7, h)), streaks);
	}
	if (m == 15) {
		float rim_ = smoothstep(0.34, 0.44, al);
		return vec4(mix(mid, core, smoothstep(0.55, 0.8, h)), max(rim_ * 0.85, al * 0.45));
	}
	if (m == 13 || m == 16) {
		// A stroke of paint: it keeps its ink, body and heart and dies by growing thin.
		float y = 1.0 - uv.y;
		float wide = 1.0 - smoothstep(0.45, 1.0, k);
		if (m == 16) {
			wide *= smoothstep(0.0, 0.07, y) * (1.0 - smoothstep(0.7, 1.0, y)) * (1.0 - smoothstep(k * 4.0 - 0.06, k * 4.0, y));
			wide *= 0.86 + 0.14 * sin(y * 22.0 * max(q2, 0.1) - t * q1 * 3.0 + sd * 7.0);
		} else {
			wide *= 0.72 + 0.28 * sin(t * 60.0 + sd * 9.0 + y * 4.0);
		}
		float s = abs(uv.x - 0.5) * 2.0 / max(wide, 0.001);
		vec3 c = mix(core, mid, smoothstep(0.3, 0.36, s));
		c = mix(c, ink, smoothstep(0.68, 0.74, s));
		return vec4(c, (1.0 - smoothstep(0.93, 1.0, s)) * step(0.02, wide));
	}
	if (m == 14) {
		return toon(ink, mid, core, al * (0.35 + 0.65 * h), h, 0.12, 0.16);
	}
	if (m == 30) {
		float n = max(q1, 5.0);
		float w = abs(fract(a / 6.2832 * n + sd * 3.0) - 0.5) * 2.0;
		float odd = mod(floor(a / 6.2832 * n + sd * 3.0), 2.0);
		float reach = mix(0.46, mix(0.96, 0.76, odd), pow(w, 1.35));
		float d = reach - r;
		float hole = smoothstep(0.42, 0.95, k) * 1.02;
		float on = smoothstep(0.0, 0.025, d) * smoothstep(hole - 0.02, hole + 0.01, r + 0.001);
		vec3 c = mix(ink, mid, smoothstep(0.075, 0.095, d));
		c = mix(c, core, smoothstep(0.24, 0.27, d));
		return vec4(c, on);
	}
	if (m == 31) {
		float turn_ = max(q1, 0.5);
		float along = fract(a / 6.2832 + 0.5) * 6.2832 / turn_;
		float drawn = smoothstep(0.0, 0.02, along) * (1.0 - smoothstep(min(k * 3.5, 1.0) - 0.02, min(k * 3.5, 1.0), along));
		float tail = smoothstep(0.35, 1.0, k);
		float thick = max(q2, 0.05) * sin(clamp((along - tail) / max(1.0 - tail, 0.01), 0.0, 1.0) * 3.1416);
		float d = min(0.96 - r, r - (0.96 - thick));
		vec3 c = mix(ink, mid, smoothstep(0.022, 0.034, d));
		c = mix(c, core, smoothstep(thick * 0.45, thick * 0.45 + 0.02, 0.96 - r - 0.03) * 0.0 + smoothstep(0.055, 0.07, d) * step(0.96 - r, thick * 0.55));
		return vec4(c, smoothstep(0.0, 0.012, d) * step(0.0, along) * step(along, 1.0) * max(drawn, 0.0));
	}
	if (m == 32) {
		float line = smoothstep(0.55, 0.56, r) * (1.0 - smoothstep(0.585, 0.6, r));
		float near_ = 1.0 - smoothstep(0.555, 0.565, r);
		float mid_band = (1.0 - smoothstep(0.735, 0.75, r)) * 0.42;
		float far_band = (1.0 - smoothstep(0.93, 0.95, r)) * 0.2;
		vec3 c = mix(mid, core, near_ * 0.75);
		c = mix(c, ink, line);
		return vec4(c, max(max(near_, line), max(mid_band, far_band)));
	}
	return toon(ink, mid, core, al, h, 0.14, 0.14);
}

// The include ends in "if (alpha < 0.004) { discard; } ALBEDO = col; ALPHA = alpha;":
// its one discard opens the block that repaints the pixel.
#define discard {} } { vec4 painted = toon_face(mode, UV, clamp(al * gain, 0.0, 1.0), h, r, a, k, age, v_seed, p, billboard, c_core.rgb, c_mid.rgb, c_edge.rgb, p1, p2, col, clamp(al * gain, 0.0, 1.0)); col = painted.rgb; alpha = clamp(painted.a, 0.0, 1.0) * fade * v_on
#include "god_glow.gdshaderinc"
