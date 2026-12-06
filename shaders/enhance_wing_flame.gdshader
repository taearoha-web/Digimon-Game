shader_type spatial;
// Wing aura look B · ปีกเพลิงหงส์ (EnhanceFx.WING_STYLE 2, EnhanceFx._wing_aura): enhanced
// wings (+10 .. +15) burn like a phoenix's. One mesh (EnhanceFx._wing_aura_mesh), one draw:
//   kind 0  a card standing behind the pair: a second, bigger pair of wings made of crisp
//           toon flame (seven flame feathers a side fanning up and out from the shoulder blades,
//           tongues licking upwards off them), in three bands: a white-hot heart, the
//           step's colour, a deeper rim. +10 a thin ember outline, growing and filling in
//           each step; from +13 the rim in a second colour; +15 a blazing pair
//   kind 1  embers flying up off the flame feathers, more each step
// [level] 0 (+10) .. 1 (+15). Animated from TIME, no script per frame; no textures.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0, 0.6, 0.2, 1.0);
// The rim's colour (the same as [color] below +13).
uniform vec4 color_b : source_color = vec4(1.0, 0.3, 0.1, 1.0);
uniform float level = 1.0;
// 0: the crowd's cheap dress (no embers, a calmer flame).
uniform float rich = 1.0;

varying float v_kind;
varying vec2 v_p;
varying float v_life;
varying float v_index;

const int FEATHERS = 7;

// How far the flame wing reaches at [u] (0 its lowest feather, 1 its highest), metres:
// longest a little above level, a feather tip every 1/FEATHERS.
float wing_reach(float u, float lv) {
	float span = 1.3 + 0.85 * lv;
	return span * (0.5 + 0.6 * pow(sin(u * 3.1416 * 0.85), 0.7));
}

void vertex() {
	v_kind = floor(COLOR.r * 8.0 + 0.5);
	v_index = COLOR.b;
	v_life = 0.0;
	if (v_kind < 0.5) {
		vec2 off = (UV - 0.5) * UV2;
		// In metres from the shoulder blades (the mesh origin).
		v_p = off + vec2(0.0, VERTEX.y);
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.45, true), 1.0);
	} else {
		// An ember: born on a flame feather's tip, flying up and out, shrinking.
		float seed = COLOR.g;
		float shown = step(v_index, 0.15 + 0.85 * level) * rich;
		float life = fract(TIME * (0.42 + 0.2 * fract(seed * 9.1)) + seed * 5.17);
		float side = seed < 0.5 ? -1.0 : 1.0;
		float u = (floor(fract(seed * 7.7) * float(FEATHERS)) + 0.5) / float(FEATHERS);
		float ang = radians(mix(-20.0, 95.0, u));
		float len = wing_reach(u, level) * mix(0.75, 1.0, fract(seed * 3.3));
		vec2 tip = vec2(0.12, 0.0) + vec2(cos(ang), sin(ang)) * len;
		vec3 at = VERTEX + vec3(side * (tip.x + 0.35 * life), tip.y + life * (0.9 + 0.7 * level) + sin(TIME * 5.0 + seed * 30.0) * 0.04, -0.2);
		float size = (1.0 - life) * shown;
		v_life = smoothstep(0.0, 0.1, life) * (1.0 - life) * shown;
		v_p = UV - 0.5;
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, at, (UV - 0.5) * UV2 * size, 0.3, false), 1.0);
	}
}

void fragment() {
	float t = TIME;
	float L = clamp(level, 0.0, 1.0);
	vec3 white = vec3(1.0, 0.97, 0.88);
	vec3 col;
	float g;
	if (v_kind < 0.5) {
		vec2 p = v_p;
		float calm = mix(0.55, 1.0, rich);
		// The flame rises: the wing is read lower down where the noise pushes it up.
		vec2 fp = vec2(abs(p.x), p.y);
		float n1 = g_noise(vec2(fp.x * 4.2 + 5.0, fp.y * 1.8 - t * 2.6));
		float n2 = g_noise(vec2(fp.x * 9.0, fp.y * 4.5 - t * 4.2) + 9.0);
		float lick = (n1 * 0.7 + n2 * 0.3) * calm;
		vec2 q = fp - vec2(0.02 * sin(fp.y * 4.0 + t * 2.5) * calm, (0.1 + 0.24 * L) * lick);
		vec2 c = q - vec2(0.12, 0.0);
		float r = length(c);
		float th = atan(c.y, c.x);
		float u = (th - radians(-20.0)) / radians(115.0);
		float uc = clamp(u, 0.0, 1.0);
		// Feather tips along the trailing edge, a feather line between each two.
		float k = float(FEATHERS);
		float tips = pow(abs(sin(uc * 3.1416 * k)), 0.55);
		float reach = wing_reach(uc, L) * (0.8 + 0.2 * tips);
		float depth = reach - r;
		float f = r / max(reach, 0.01);
		float amask = smoothstep(-0.04, 0.05, u) * smoothstep(1.06, 0.95, u);
		float inside = smoothstep(-0.008, 0.008, depth) * amask;
		// Crisp toon bands from the root out: a white-hot heart (from +12), the step's
		// colour, the rim in the second colour.
		float rim_w = 0.07 + 0.06 * L;
		float rim = inside * smoothstep(rim_w + 0.008, rim_w - 0.008, depth);
		float heart_at = 0.3 + 0.12 * L;
		float heart = inside * smoothstep(heart_at + 0.02, heart_at - 0.02, f) * smoothstep(0.15, 0.45, L);
		float lines = inside * smoothstep(0.9, 0.995, abs(cos(uc * 3.1416 * k))) * smoothstep(0.35, 0.5, f) * (1.0 - rim);
		float glow = exp(-max(-depth, 0.0) * 5.0) * amask * (1.0 - inside) * (0.3 + 0.3 * L);
		// +10 / +11 mostly the burning rim; the body fills in by +13.
		float fill = mix(0.2, 1.0, smoothstep(0.1, 0.6, L));
		float body = inside * (1.0 - rim) * fill;
		// The flame a little richer than the step's colour (a pale gold would read as cream).
		vec3 deep = clamp(mix(vec3(dot(color.rgb, vec3(0.3, 0.55, 0.15))), color.rgb, 1.6), 0.0, 1.0);
		vec3 hot = mix(color.rgb, white, 0.6);
		vec3 tone = mix(deep, color_b.rgb, max(rim, lines * 0.75));
		tone = mix(tone, hot, heart);
		float flick = 0.9 + 0.1 * sin(t * 8.0 + p.y * 5.0);
		g = (rim * 1.1 + body * (0.85 + 0.25 * L) + heart * 0.25) * flick + glow;
		vec2 edge = smoothstep(vec2(0.5), vec2(0.42), abs(UV - 0.5));
		g *= edge.x * edge.y;
		// The hero's own body stays clear in front: dimmer in the middle.
		g *= 1.0 - 0.5 * exp(-dot(p / vec2(0.3, 0.65), p / vec2(0.3, 0.65)));
		col = inside > 0.01 ? tone : mix(color.rgb, color_b.rgb, 0.4);
		ALPHA = clamp(g * mix(0.5, 0.88, inside), 0.0, 0.92);
	} else {
		// An ember: a hot round core in a soft halo.
		float r = length(v_p) * 2.0;
		float core = smoothstep(0.35, 0.15, r);
		float halo = exp(-r * r * 4.0);
		g = (core + halo * 0.6) * v_life;
		col = mix(color_b.rgb, white, core * 0.8);
		ALPHA = clamp(g * 0.8, 0.0, 0.95);
	}
	if (g <= 0.003) {
		discard;
	}
	ALBEDO = col * g;
}
