shader_type spatial;
// Wing aura look A · รัศมีเทวทูต (EnhanceFx.WING_STYLE 1, EnhanceFx._wing_aura): enhanced
// wings (+10 .. +15) shine like a seraph's. One mesh (EnhanceFx._wing_aura_mesh), one draw:
//   kind 0  a card standing behind the pair: a soft bloom in the shape of the spread wings,
//           from +11 rays of light fanning out from the shoulder blades, from +12 a great
//           ring of light behind them, from +13 twinkling stars, +14 a second ring of rune
//           ticks turning the other way, +15 the rays in every colour of the rainbow
//   kind 1  light feathers drifting and rocking down from the wings, more each step
// [level] 0 (+10) .. 1 (+15). Animated from TIME, no script per frame; no textures.
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0, 0.88, 0.54, 1.0);
uniform float level = 1.0;
// 0: the crowd's cheap dress (no feathers, no stars).
uniform float rich = 1.0;

varying float v_kind;
varying vec2 v_p;
varying float v_life;
varying float v_index;

// The card is placed in metres from the shoulder blades (the mesh origin).
const float SHOULDER_Y = 0.0;

void vertex() {
	v_kind = floor(COLOR.r * 8.0 + 0.5);
	v_index = COLOR.b;
	v_life = 0.0;
	if (v_kind < 0.5) {
		vec2 off = (UV - 0.5) * UV2;
		v_p = off + vec2(0.0, VERTEX.y);
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.42, true), 1.0);
	} else {
		// A feather: falls from the wings' height, rocking side to side as it goes.
		float seed = COLOR.g;
		float shown = step(v_index, 0.2 + 0.8 * level) * rich;
		float life = fract(TIME * (0.16 + 0.05 * fract(seed * 13.7)) + seed * 7.31);
		float side = seed < 0.5 ? -1.0 : 1.0;
		float spread = 0.4 + 1.7 * fract(seed * 5.3);
		vec3 at = VERTEX + vec3(side * spread * (1.0 + 0.25 * life) + sin(TIME * 1.7 + seed * 40.0) * 0.18 * life,
			1.7 - 2.6 * life, -0.15 + 0.3 * fract(seed * 3.1));
		float rock = sin(TIME * 2.3 + seed * 17.0) * 0.6 + side * 0.4;
		vec2 corner = UV - 0.5;
		corner = mat2(vec2(cos(rock), sin(rock)), vec2(-sin(rock), cos(rock))) * (corner * UV2);
		float fade = smoothstep(0.0, 0.12, life) * smoothstep(1.0, 0.75, life);
		v_life = fade * shown;
		v_p = UV - 0.5;
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, at, corner * shown, 0.05, false), 1.0);
	}
}

vec3 rainbow(float h) {
	return clamp(abs(fract(h + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0);
}

float star4(vec2 q, float size) {
	q /= size;
	float arms = exp(-abs(q.x) * 60.0) * exp(-abs(q.y) * 6.0) + exp(-abs(q.y) * 60.0) * exp(-abs(q.x) * 6.0);
	return arms + exp(-dot(q, q) * 400.0) * 1.5;
}

void fragment() {
	float t = TIME;
	float L = clamp(level, 0.0, 1.0);
	float breath = 0.85 + 0.15 * sin(t * 1.6);
	vec3 white = vec3(1.0, 0.98, 0.93);
	vec3 col;
	float g;
	if (v_kind < 0.5) {
		vec2 p = v_p;
		vec2 c = p - vec2(0.0, SHOULDER_Y);
		float r = length(c);
		float a = atan(c.x, c.y);
		// The bloom: two soft lobes raised up and out like the spread wings.
		vec2 q = vec2(abs(c.x), c.y) - vec2(1.0, 0.55);
		q = mat2(vec2(0.8, -0.6), vec2(0.6, 0.8)) * q;
		float lobe = exp(-dot(q / vec2(1.35, 0.72), q / vec2(1.35, 0.72)) * 1.6);
		float core = exp(-r * r * 3.0);
		float bloom = (lobe * (0.75 + 0.3 * L) + core * 0.55) * breath;
		// Rays fanning out from the shoulder blades (from +11): fine ones turning slowly,
		// light streaming outwards along them.
		float ray_on = smoothstep(0.1, 0.3, L);
		float n = 18.0 + 10.0 * floor(L * 2.99);
		float fine = pow(0.5 + 0.5 * sin(a * n + t * 0.35), 12.0 - 4.0 * L);
		float broad = pow(0.5 + 0.5 * sin(a * 6.0 - t * 0.18), 4.0);
		float stream = 0.65 + 0.35 * sin(r * 8.0 - t * 3.0);
		float reach = 1.3 + 1.1 * L;
		float rays = (fine * 0.9 + broad * 0.45) * stream * smoothstep(reach, reach * 0.35, r) * smoothstep(0.08, 0.3, r) * ray_on;
		// The great ring (from +12) and the rune ring turning the other way (+14).
		float ring_r = 1.5 + 0.02 * sin(t * 0.9);
		float ring = exp(-pow((r - ring_r) / 0.035, 2.0)) * 1.4 + exp(-pow((r - ring_r) / 0.2, 2.0)) * 0.35;
		ring *= smoothstep(0.3, 0.5, L);
		float ticks = 0.0;
		if (L > 0.7) {
			float ra = a - t * 0.25;
			float tick = smoothstep(0.55, 0.85, abs(sin(ra * 24.0))) * step(0.0, sin(ra * 3.0 + 1.0) + 0.6);
			ticks = (exp(-pow((r - 1.78) / 0.025, 2.0)) + tick * exp(-pow((r - 1.87) / 0.06, 2.0)) * 0.9) * smoothstep(0.7, 0.9, L);
		}
		// Twinkling stars round the wings (from +13).
		float stars = 0.0;
		if (rich > 0.5 && L > 0.5) {
			for (int i = 0; i < 7; i++) {
				float fi = float(i);
				vec2 sp = vec2(sin(fi * 2.4 + 0.5) * (1.3 + 0.7 * fract(fi * 0.37)), 0.5 + cos(fi * 1.7) * 1.1);
				float tw = pow(max(sin(t * 1.4 + fi * 2.1), 0.0), 3.0);
				stars += star4(p - sp, 0.55 + 0.55 * tw) * tw;
			}
			stars *= smoothstep(0.5, 0.65, L);
		}
		vec2 edge = smoothstep(vec2(0.5), vec2(0.36), abs(UV - 0.5));
		// Never down into the ground (the hero's feet are about 1.2 m below the shoulders).
		float fade = edge.x * edge.y * smoothstep(-1.15, -0.55, p.y);
		g = (bloom + rays * (0.75 + 0.5 * L) + ring + ticks + stars * 1.2) * fade;
		vec3 tint = color.rgb;
		// +15: the rays and rings in every colour of the rainbow round a white-gold heart.
		float prism = smoothstep(0.9, 1.0, L);
		vec3 bow = mix(tint, rainbow(a / 6.2832 + t * 0.05) * 0.85 + 0.25, 0.75);
		vec3 lit = mix(tint, bow, prism * clamp(rays * 2.0 + ring + ticks, 0.0, 1.0));
		col = mix(lit, white, clamp(core * 0.6 + stars * 0.8 + ring * 0.25, 0.0, 0.9));
		ALPHA = clamp(g * 0.6, 0.0, 0.92);
	} else {
		// A feather of light: a slim vane, widest above the middle, with a bright shaft.
		vec2 q = v_p;
		float yy = clamp(q.y + 0.5, 0.0, 1.0);
		float width = 0.44 * pow(sin(3.1416 * yy), 0.7) * (0.55 + 0.45 * yy);
		float body = smoothstep(width + 0.002, width * 0.45, abs(q.x));
		float shaft = exp(-abs(q.x) * 36.0) * smoothstep(0.5, 0.3, abs(q.y));
		g = (body * 0.75 + shaft * 0.8) * v_life;
		col = mix(color.rgb, white, 0.35 + shaft * 0.5);
		ALPHA = clamp(g * 0.75, 0.0, 0.9);
	}
	if (g <= 0.003) {
		discard;
	}
	ALBEDO = col * g;
}
