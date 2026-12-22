shader_type spatial;
// Wing aura look C · ปีกผลึกเพชร (EnhanceFx.WING_STYLE 3, EnhanceFx._wing_aura): enhanced
// wings (+10 .. +15) grow a second, greater pair cut from crystal. One mesh
// (EnhanceFx._wing_aura_mesh), one draw:
//   kind 0  a card standing behind the pair: long gem shards fanning up and out from the
//           shoulder blades like flight feathers, each cut in two facets (a lit face and
//           a shaded one) with a white edge; a band of light sweeps out along them. +10
//           five shards a side, one more each step (+13 a second, shorter row in front),
//           +15 the shards refract every colour of the rainbow; a glint flashes on the tips
//   kind 1  diamond sparkles twinkling round the wings, more each step
// [level] 0 (+10) .. 1 (+15). Animated from TIME, no script per frame; no textures.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"

uniform vec4 color : source_color = vec4(0.6, 0.9, 1.0, 1.0);
uniform float level = 1.0;
// 0: the crowd's cheap dress (no sparkles, no glints).
uniform float rich = 1.0;

varying float v_kind;
varying vec2 v_p;
varying float v_life;
varying float v_index;

const int SHARDS = 10;

void vertex() {
	v_kind = floor(COLOR.r * 8.0 + 0.5);
	v_index = COLOR.b;
	v_life = 0.0;
	if (v_kind < 0.5) {
		vec2 off = (UV - 0.5) * UV2;
		v_p = off + vec2(0.0, VERTEX.y);
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.45, true), 1.0);
	} else {
		// A sparkle: hangs about the wings, twinkling in and out where it is.
		float seed = COLOR.g;
		float shown = step(v_index, 0.2 + 0.8 * level) * rich;
		float life = fract(TIME * (0.35 + 0.25 * fract(seed * 11.3)) + seed * 6.13);
		float side = seed < 0.5 ? -1.0 : 1.0;
		float ang = radians(mix(-10.0, 100.0, fract(seed * 7.7)));
		float rad = mix(0.7, 2.2 + 0.5 * level, fract(seed * 3.9));
		vec3 at = VERTEX + vec3(side * (0.12 + cos(ang) * rad), sin(ang) * rad + 0.1 * life, -0.1);
		float tw = sin(life * 3.1416);
		v_life = tw * tw * shown;
		v_p = UV - 0.5;
		float spin = TIME * 1.5 + seed * 20.0;
		vec2 corner = mat2(vec2(cos(spin), sin(spin)), vec2(-sin(spin), cos(spin))) * ((UV - 0.5) * UV2);
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, at, corner * (0.4 + 0.8 * tw) * shown, 0.2, false), 1.0);
	}
}

vec3 rainbow(float h) {
	return clamp(abs(fract(h + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
}

float star4(vec2 q, float size) {
	q /= size;
	float arms = exp(-abs(q.x) * 50.0) * exp(-abs(q.y) * 5.0) + exp(-abs(q.y) * 50.0) * exp(-abs(q.x) * 5.0);
	return arms + exp(-dot(q, q) * 300.0) * 1.5;
}

void fragment() {
	float t = TIME;
	float L = clamp(level, 0.0, 1.0);
	vec3 white = vec3(0.96, 0.99, 1.0);
	vec3 col;
	float g;
	if (v_kind < 0.5) {
		vec2 p = v_p;
		vec2 c = vec2(abs(p.x), p.y) - vec2(0.12, -0.05);
		float count = 5.0 + floor(L * 5.0 + 0.01);
		float span = 1.5 + 0.9 * L;
		float best = 0.0;
		float facet = 0.0;
		float edge = 0.0;
		float along_best = 0.0;
		float id_best = 0.0;
		float tip_glint = 0.0;
		// Two rows: the long flight shards, then (from +13) a shorter row in front.
		for (int row = 0; row < 2; row++) {
			float fr = float(row);
			if (row == 1 && L < 0.55) {
				break;
			}
			for (int i = 0; i < SHARDS; i++) {
				float fi = float(i);
				if (fi >= count) {
					break;
				}
				float u = (fi + 0.5) / count;
				float ang = radians(mix(-18.0, 98.0, u) + fr * 6.0);
				vec2 dir = vec2(cos(ang), sin(ang));
				vec2 nrm = vec2(-dir.y, dir.x);
				float len = span * (0.55 + 0.5 * pow(sin(u * 3.1416 * 0.9), 0.6)) * (1.0 - 0.42 * fr);
				float wide = (0.12 + 0.05 * L) * (1.0 - 0.25 * fr) * (0.8 + 0.4 * sin(u * 3.1416));
				float along = dot(c, dir);
				float across = dot(c, nrm);
				float s = along / len;
				// A kite: widest a third of the way out, a sharp point at the tip.
				float w = wide * min(s / 0.32, (1.0 - s) / 0.68);
				float d = w - abs(across);
				float inside = smoothstep(-0.006, 0.006, d) * step(0.0, s) * step(s, 1.0);
				if (inside > best) {
					best = inside;
					facet = across * (1.0 - 2.0 * fr) > 0.0 ? 1.0 : 0.0;
					edge = smoothstep(0.03, 0.0, d) + smoothstep(0.012, 0.0, abs(across)) * 0.55;
					along_best = s;
					id_best = fi + fr * 17.0;
				}
				if (rich > 0.5) {
					vec2 tip = dir * len;
					float flash = pow(max(sin(t * 1.3 + fi * 1.9 + fr * 3.0), 0.0), 8.0);
					tip_glint = max(tip_glint, star4(c - tip, 0.5 + 0.4 * flash) * flash);
				}
			}
		}
		// A band of light sweeping out along every shard.
		float sweep = exp(-pow((along_best - fract(t * 0.45 + id_best * 0.07)) / 0.09, 2.0));
		vec3 base = color.rgb;
		vec3 lit = mix(base, white, 0.55);
		vec3 shade = base * vec3(0.55, 0.65, 0.85);
		// +15: each shard catches a different colour, the colours drifting.
		float prism = smoothstep(0.85, 1.0, L);
		vec3 bow = rainbow(id_best * 0.13 + along_best * 0.3 + t * 0.08) * 0.8 + 0.3;
		lit = mix(lit, mix(bow, white, 0.35), prism);
		shade = mix(shade, bow * 0.7, prism);
		vec3 tone = mix(shade, lit, facet);
		tone = mix(tone, white, clamp(edge * 0.8 + sweep * 0.7, 0.0, 1.0));
		// A cold bloom round the pair.
		vec2 q = vec2(abs(p.x), p.y) - vec2(0.9, 0.6);
		float bloom = exp(-dot(q / vec2(1.4, 0.9), q / vec2(1.4, 0.9)) * 1.5) * (0.25 + 0.2 * L) * (1.0 - best);
		float body_on = best * (0.55 + 0.2 * facet + 0.25 * L);
		g = body_on + best * (edge * 0.6 + sweep * 0.5) + bloom + tip_glint * 1.1;
		vec2 frame = smoothstep(vec2(0.5), vec2(0.4), abs(UV - 0.5));
		g *= frame.x * frame.y;
		// The hero's own body stays clear in front: dimmer in the middle.
		g *= 1.0 - 0.45 * exp(-dot(p / vec2(0.3, 0.65), p / vec2(0.3, 0.65)));
		col = best > 0.01 ? tone : mix(base, white, clamp(tip_glint, 0.0, 1.0));
		ALPHA = clamp(g * mix(0.45, 0.8, best), 0.0, 0.92);
	} else {
		// A diamond sparkle: a four-pointed star with a white heart.
		float s = star4(v_p, 1.0);
		g = s * v_life;
		col = mix(color.rgb, white, 0.7);
		ALPHA = clamp(g * 0.8, 0.0, 0.95);
	}
	if (g <= 0.003) {
		discard;
	}
	ALBEDO = col * g;
}
