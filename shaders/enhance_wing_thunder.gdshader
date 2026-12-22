shader_type spatial;
// Wing aura look E · ปีกอัสนีเทพ (EnhanceFx.WING_STYLE 5, EnhanceFx._wing_aura): enhanced
// wings (+10 .. +15) crackle into a second, greater pair made of lightning. One mesh
// (EnhanceFx._wing_aura_mesh), one draw:
//   kind 0  a card standing behind the pair: a lightning bolt for each flight feather,
//           forking from the shoulder blades out to the tip, re-struck many times a
//           second, white-hot cores in a glow of the step's colour; arcs leap between
//           the tips along the trailing edge, a charged haze fills the wing. +10 four
//           bolts a side, one more each step, forks from +12, the haze from +13, +15 a
//           second colour (WING_FLAME_RIMS) running through the bolts and a halo flash
//   kind 1  sparks spitting off the bolts, more each step
// [level] 0 (+10) .. 1 (+15). Animated from TIME, no script per frame; no textures.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"

uniform vec4 color : source_color = vec4(0.5, 0.8, 1.0, 1.0);
uniform vec4 color_b : source_color = vec4(0.7, 0.4, 1.0, 1.0);
uniform float level = 1.0;
// 0: the crowd's cheap dress (no sparks, the bolts re-struck less often).
uniform float rich = 1.0;

varying float v_kind;
varying vec2 v_p;
varying float v_life;
varying float v_index;

const int BOLTS = 9;

float wing_reach(float u, float lv) {
	float span = 1.4 + 0.85 * lv;
	return span * (0.5 + 0.6 * pow(sin(u * 3.1416 * 0.85), 0.7));
}

void vertex() {
	v_kind = floor(COLOR.r * 8.0 + 0.5);
	v_index = COLOR.b;
	v_life = 0.0;
	if (v_kind < 0.5) {
		vec2 off = (UV - 0.5) * UV2;
		v_p = off + vec2(0.0, VERTEX.y);
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.45, true), 1.0);
	} else {
		// A spark: thrown off a bolt somewhere along the wing, flying out fast, falling.
		float seed = COLOR.g;
		float shown = step(v_index, 0.15 + 0.85 * level) * rich;
		float life = fract(TIME * (0.9 + 0.6 * fract(seed * 9.1)) + seed * 5.17);
		float side = seed < 0.5 ? -1.0 : 1.0;
		float u = fract(seed * 7.7);
		float ang = radians(mix(-20.0, 95.0, u));
		vec2 from = vec2(0.12, 0.0) + vec2(cos(ang), sin(ang)) * wing_reach(u, level) * mix(0.4, 1.0, fract(seed * 3.3));
		vec2 dir = vec2(cos(ang + 0.6 * (fract(seed * 13.0) - 0.5)), sin(ang));
		vec2 at2 = from + dir * life * 0.8 + vec2(0.0, -0.6 * life * life);
		vec3 at = VERTEX + vec3(side * at2.x, at2.y, -0.15);
		v_life = (1.0 - life) * shown;
		v_p = UV - 0.5;
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, at, (UV - 0.5) * UV2 * (1.0 - life) * shown, 0.3, false), 1.0);
	}
}

// The bolt's sideways offset at [s] (0 root .. 1 tip) for strike [k]: jagged, pinned at the root.
float zig(float s, float k, float seed) {
	float a = g_noise(vec2(s * 7.0, seed * 13.0 + k * 3.7)) - 0.5;
	float b = g_noise(vec2(s * 19.0, seed * 7.0 + k * 5.3)) - 0.5;
	return (a * 0.22 + b * 0.08) * smoothstep(0.0, 0.25, s);
}

void fragment() {
	float t = TIME;
	float L = clamp(level, 0.0, 1.0);
	vec3 white = vec3(0.95, 0.98, 1.0);
	vec3 col;
	float g;
	if (v_kind < 0.5) {
		vec2 p = v_p;
		vec2 fp = vec2(abs(p.x), p.y);
		vec2 c = fp - vec2(0.12, 0.0);
		float side = p.x < 0.0 ? 1.0 : 0.0;
		// Re-struck many times a second (each side on its own beat).
		float strike = floor(t * mix(6.0, 13.0, rich) + side * 0.5);
		float count = 4.0 + floor(L * 5.0 + 0.01);
		float core = 0.0;
		float glow = 0.0;
		float second = 0.0;
		for (int i = 0; i < BOLTS; i++) {
			float fi = float(i);
			if (fi >= count) {
				break;
			}
			float u = (fi + 0.5) / count;
			float ang = radians(mix(-18.0, 96.0, u));
			vec2 dir = vec2(cos(ang), sin(ang));
			vec2 nrm = vec2(-dir.y, dir.x);
			float len = wing_reach(u, L);
			float along = dot(c, dir);
			float s = along / len;
			float on = step(0.0, s) * smoothstep(1.04, 0.98, s);
			float seed = fi + side * 31.0;
			float d = abs(dot(c, nrm) - zig(s, strike, seed) * len * 0.45);
			// Bolts flicker: now and then one drops out for a strike.
			float lit = step(0.18, g_hash(vec2(seed, strike)));
			float w = 0.012 + 0.008 * L;
			core += smoothstep(w, w * 0.3, d) * on * lit;
			glow += exp(-d * (16.0 - 5.0 * L)) * on * lit;
			// A fork off the middle (from +12).
			if (L > 0.35) {
				float fs = 0.45 + 0.15 * g_hash(vec2(seed, 2.0));
				vec2 fo = dir * len * fs + nrm * zig(fs, strike, seed) * len * 0.45;
				float fa = ang + (g_hash(vec2(seed, strike + 9.0)) > 0.5 ? 0.45 : -0.45);
				vec2 fd = vec2(cos(fa), sin(fa));
				vec2 fn = vec2(-fd.y, fd.x);
				vec2 fc = c - fo;
				float fl = len * 0.42;
				float fs2 = dot(fc, fd) / fl;
				float fon = step(0.0, fs2) * smoothstep(1.0, 0.85, fs2) * smoothstep(0.35, 0.5, L);
				float fdd = abs(dot(fc, fn) - zig(fs2, strike + 1.0, seed + 5.0) * fl * 0.5);
				core += smoothstep(w * 0.8, w * 0.25, fdd) * fon * lit;
				glow += exp(-fdd * 18.0) * fon * lit * 0.7;
			}
			second = max(second, step(0.5, g_hash(vec2(seed, 4.0))));
		}
		// Arcs leaping from tip to tip along the trailing edge.
		float r = length(c);
		float th = atan(c.y, c.x);
		float uu = clamp((th - radians(-18.0)) / radians(114.0), 0.0, 1.0);
		float edge_r = wing_reach(uu, L) * (0.97 + 0.05 * (g_noise(vec2(uu * 25.0, strike * 1.7)) - 0.5) * 2.0);
		float arc_d = abs(r - edge_r);
		float arcs = (smoothstep(0.016, 0.004, arc_d) + exp(-arc_d * 22.0) * 0.4) * smoothstep(-0.02, 0.05, uu) * smoothstep(1.02, 0.95, uu);
		arcs *= 0.55 + 0.45 * step(0.4, g_hash(vec2(floor(uu * 6.0), strike)));
		// The charged haze inside the wing (from +13).
		float wing_in = smoothstep(0.02, -0.02, r - edge_r) * smoothstep(0.5, 0.65, L);
		float haze = wing_in * (0.18 + 0.12 * g_noise(c * 6.0 + vec2(0.0, -t * 3.0)));
		// +15: a flash lights the whole pair now and then.
		float flash = smoothstep(0.85, 1.0, L) * pow(max(sin(t * 0.9), 0.0), 30.0);
		float bloom = exp(-dot(c / vec2(1.3, 1.0), c / vec2(1.3, 1.0)) * 1.2) * (0.15 + 0.15 * L + flash);
		vec3 tint = color.rgb;
		vec3 two = mix(tint, color_b.rgb, smoothstep(0.85, 1.0, L));
		g = core * 1.3 + glow * (0.35 + 0.25 * L) + arcs * 0.9 + haze + bloom;
		vec2 frame = smoothstep(vec2(0.5), vec2(0.4), abs(UV - 0.5));
		g *= frame.x * frame.y * smoothstep(-1.15, -0.55, p.y);
		// The hero's own body stays clear in front: dimmer in the middle.
		g *= 1.0 - 0.5 * exp(-dot(p / vec2(0.3, 0.65), p / vec2(0.3, 0.65)));
		vec3 glow_col = mix(tint, two, 0.5 + 0.5 * sin(t * 3.0 + c.y * 4.0));
		col = mix(glow_col, white, clamp(core * 0.9 + flash, 0.0, 1.0));
		ALPHA = clamp(g * 0.7, 0.0, 0.92);
	} else {
		// A spark: a hot point with a short glow.
		float r = length(v_p) * 2.0;
		float hot = smoothstep(0.35, 0.1, r);
		float halo = exp(-r * r * 5.0);
		g = (hot + halo * 0.5) * v_life;
		col = mix(color.rgb, white, hot);
		ALPHA = clamp(g * 0.85, 0.0, 0.95);
	}
	if (g <= 0.003) {
		discard;
	}
	ALBEDO = col * g;
}
