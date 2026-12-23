shader_type spatial;
// Aura look 3 · ริบบิ้นดารา (AuraLook): silk ribbons of light and stardust, two flowing hues.
//   kind 0  a pool of night sky on the ground: stars, a constellation, a thin silver ring
//   kind 1  a soft aurora behind the hero (from +13)
//   kind 2  the class's motifs carried round by the ribbons
//   kind 3  the body's ribbons (UV.x along 0..1, UV.y across; COLOR.g the ribbon's phase)
//   kind 4  the weapon's ribbon, wound round it (geometry in the weapon's space)
//   kind 5  aurora veils flowing off the wings, stardust falling
//   kind 6  a glint on the weapon
//   kind 7  a glint round the hero, never before the face
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"
#include "res://shaders/aura_look.gdshaderinc"

uniform vec4 color : source_color = vec4(0.5, 0.8, 1.0, 1.0);
uniform vec4 second : source_color = vec4(1.0, 0.6, 0.9, 1.0);
uniform float level = 1.0;
uniform float motif = 0.0;
uniform float points = 8.0;
uniform float energy = 1.0;

varying flat float v_kind;
varying vec2 v_p;
varying flat float v_seed;
varying float v_fade;

// Where a body ribbon runs at [u] of its length.
vec3 ribbon(float u, float seed, float t) {
	float a = seed * TAU + u * TAU * 1.05 + t * 0.6;
	float r = mix(1.06, 0.7, smoothstep(0.0, 0.8, u)) + 0.05 * sin(u * 9.0 + t * 1.6 + seed * 7.0);
	float y = mix(0.12, 1.75, pow(u, 1.1)) + 0.07 * sin(u * 7.0 - t * 1.4 + seed * 9.0);
	return vec3(sin(a) * r, y, cos(a) * r);
}

void vertex() {
	v_kind = floor(COLOR.r * 8.0 + 0.5);
	v_seed = COLOR.g;
	v_fade = 1.0;
	v_p = (UV - 0.5) * UV2;
	if (v_kind > 4.5 && v_kind < 5.5) {
		POSITION = l_behind(PROJECTION_MATRIX, (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, 1.8);
	} else if (v_kind < 0.5) {
		POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	} else if (v_kind < 1.5) {
		vec2 off = (UV - 0.5) * UV2;
		v_p = off + vec2(0.0, VERTEX.y);
		POSITION = l_behind(PROJECTION_MATRIX, g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.0, true), 1.9);
	} else if (v_kind < 2.5) {
		float u = fract(TIME * 0.11 + v_seed);
		vec3 at = ribbon(u, fract(v_seed * 3.0) * 0.4, TIME) * vec3(1.12, 1.0, 1.12);
		at.y += 0.12 * sin(v_seed * 40.0);
		v_fade = smoothstep(0.0, 0.12, u) * smoothstep(1.0, 0.8, u) * g_face_guard(MODEL_MATRIX, INV_VIEW_MATRIX, at);
		vec2 off = (UV - 0.5) * UV2.x;
		v_p = (UV - 0.5) * 2.4;
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, at, off, 0.0, false), 1.0);
	} else if (v_kind < 3.5) {
		vec3 at = ribbon(UV.x, v_seed, TIME);
		float wide = 0.13 * pow(max(sin(3.14159 * UV.x), 0.0), 0.75) * (0.72 + 0.28 * sin(UV.x * 11.0 + TIME * 1.1));
		vec3 lean = normalize(vec3(at.x, 0.0, at.z)) * (0.45 * sin(UV.x * 8.0 + TIME * 1.3 + v_seed * 5.0));
		vec3 across = normalize(vec3(0.0, 1.0, 0.0) + lean);
		v_fade = g_face_guard(MODEL_MATRIX, INV_VIEW_MATRIX, at);
		at += across * (UV.y - 0.5) * 2.0 * wide;
		v_p = UV;
		POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(at, 1.0);
	} else if (v_kind < 4.5) {
		v_p = UV;
		POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	} else {
		v_p = (UV - 0.5) * 2.0;
		vec2 off = (UV - 0.5) * UV2.x * (0.75 + 0.45 * sin(TIME * 2.3 + v_seed * 17.0));
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, -0.06, false), 1.0);
		if (v_kind > 6.5) {
			v_fade = smoothstep(0.75, 0.15, 1.0 - g_face_guard(MODEL_MATRIX, INV_VIEW_MATRIX, VERTEX));
		}
	}
}

// Tiny stars scattered on a grid.
float stars(vec2 p, float n, float t) {
	vec2 c = floor(p * n);
	vec2 f = fract(p * n) - 0.5;
	float h = g_hash(c);
	vec2 o = (vec2(h, g_hash(c + 5.3)) - 0.5) * 0.5;
	float tw = 0.45 + 0.55 * sin(t * (1.5 + 2.0 * h) + h * 40.0);
	return step(0.62, h) * l_glint((f - o) * 1.6) * tw;
}

// A strip of silk: soft body, bright hems, sheen running along it.
vec4 silk(vec2 uv, float t, float seed) {
	float across = (uv.y - 0.5) * 2.0;
	float edge = abs(across);
	float ends = smoothstep(0.0, 0.12, uv.x) * smoothstep(1.0, 0.86, uv.x);
	// One ribbon is the class's colour with pearl hems, its companion pearl with coloured hems.
	float pearl = step(0.25, seed);
	vec3 hue = mix(color.rgb, second.rgb, 0.5 + 0.5 * sin(uv.x * 5.0 - t * 1.4 + seed * 4.0));
	vec3 white = mix(hue, vec3(1.0), 0.82);
	float fold = 0.5 + 0.5 * sin(uv.x * 15.0 - t * 1.9 + across * 0.9);
	vec3 inside = mix(mix(hue * hue * 0.85, hue * 1.1, fold), mix(mix(hue, vec3(1.0), 0.45), vec3(1.0, 0.99, 0.97), fold), pearl);
	float line = smoothstep(0.7, 0.78, edge);
	float thread = l_line(across - 0.4, 0.045) + l_line(across + 0.4, 0.045);
	float sheen = pow(0.5 + 0.5 * sin(uv.x * 9.0 - t * 3.2 - across * 0.8), 12.0);
	vec3 c = mix(inside, mix(white, color.rgb, pearl), clamp(line + thread * 0.55, 0.0, 1.0));
	c = mix(c, vec3(1.0), sheen * 0.7);
	// Stardust woven into the silk.
	float dust = stars(vec2(uv.x * 7.0, uv.y * 0.9 + seed), 3.0, t * 1.6);
	c = mix(c, vec3(1.0), clamp(dust, 0.0, 1.0));
	return vec4(c, (0.9 + 0.08 * line) * ends);
}

void fragment() {
	float t = TIME;
	vec3 col = vec3(0.0);
	float alpha = 0.0;
	if (v_kind < 0.5) {
		vec2 p = v_p;
		float r = length(p);
		float a = atan(p.x, p.y);
		float swirl = l_fbm(vec2(a * 1.0 + sin(a) * 2.0 + r * 3.0 - t * 0.35, r * 3.0 + cos(a) * 2.0 - t * 0.2));
		vec3 night = mix(color.rgb * color.rgb * 0.3, second.rgb * 0.42, smoothstep(0.35, 0.7, swirl));
		float disc = smoothstep(1.14, 1.02, r + (swirl - 0.5) * 0.12);
		col = night * disc * 0.72;
		alpha = disc * 0.72;
		float lines = l_line(r - 1.18, 0.008) + l_line(length(p - vec2(0.05, 0.03)) - 1.24, 0.004) * 0.8;
		vec2 q = l_rot(t * 0.1) * p;
		float n = points;
		float k = floor(atan(q.x, q.y) / TAU * n + 0.5);
		vec2 m = l_rot(k / n * TAU) * q;
		float jag = 0.12 * sin(k * 2.4);
		float con = l_line(l_seg(q, vec2(sin(k / n * TAU), cos(k / n * TAU)) * (0.8 + jag), vec2(sin((k + 1.0) / n * TAU), cos((k + 1.0) / n * TAU)) * (0.8 + 0.12 * sin((k + 1.0) * 2.4))), 0.003)
			+ l_line(l_seg(q, vec2(sin(k / n * TAU), cos(k / n * TAU)) * (0.8 + jag), vec2(sin((k - 1.0) / n * TAU), cos((k - 1.0) / n * TAU)) * (0.8 + 0.12 * sin((k - 1.0) * 2.4))), 0.003);
		float dots = l_glint((m - vec2(0.0, 0.8 + jag)) * 5.0) + stars(p, 6.0, t) * disc;
		float mo = l_fill(l_motif((m - vec2(0.0, 1.2)) / 0.085, motif) * 0.085);
		float core = clamp(lines + con * 0.7 + dots + mo, 0.0, 1.0);
		vec3 silver = mix(mix(color.rgb, second.rgb, 0.5 + 0.5 * sin(a * 2.0 + t)), vec3(1.0), 0.7);
		col = mix(col, silver, core);
		alpha = mix(alpha, 1.0, core);
		float halo = exp(-abs(r - 1.18) * 14.0) * 0.4 * (1.0 - core);
		col += color.rgb * halo;
		alpha = max(alpha, halo * 0.5);
	} else if (v_kind < 1.5) {
		vec2 p = v_p;
		float d = max(g_body(p), 0.0);
		vec2 e = smoothstep(vec2(0.5), vec2(0.34), abs(UV - 0.5));
		// Curtains of aurora rising behind, drawn in two hues.
		float bend = p.x + 0.22 * sin(p.y * 1.8 - t * 0.9) + 0.1 * sin(p.y * 4.1 + t * 1.3);
		float fold = pow(0.5 + 0.5 * sin(bend * 8.5 + sin(p.y * 1.3 + t * 0.5) * 1.6), 2.2);
		float veil = fold * exp(-d * 1.7) * smoothstep(0.05, 0.6, p.y) * smoothstep(3.0, 1.5, p.y);
		vec3 hue = mix(color.rgb, second.rgb, smoothstep(0.4, 2.4, p.y + 0.4 * sin(bend * 3.0)));
		float st = stars(p + vec2(0.0, -t * 0.05), 3.2, t) * smoothstep(1.5, 0.3, d) * 0.9;
		float on = smoothstep(0.55, 0.62, level) * e.x * e.y;
		col = (mix(hue, vec3(1.0), 0.18) * veil * 0.95 + vec3(1.0) * st) * on;
		alpha = clamp((veil * 0.72 + st) * on, 0.0, 1.0);
	} else if (v_kind < 2.5) {
		float d = l_motif(l_rot(t * 1.1 + v_seed * 20.0) * v_p, motif);
		float f = l_fill(d);
		float halo = exp(-max(d, 0.0) * 4.0) * 0.4 * smoothstep(1.2, 0.7, length(v_p));
		vec3 hue = fract(v_seed * 5.0) > 0.5 ? color.rgb : second.rgb;
		col = mix(hue * halo, mix(hue, vec3(1.0), 0.5), f) * v_fade;
		alpha = mix(halo * 0.5, 1.0, f) * v_fade;
		float on = step(v_seed, 0.25 + 0.75 * level);
		col *= on;
		alpha *= on;
	} else if (v_kind < 3.5) {
		vec4 s = silk(v_p, t, v_seed);
		float on = v_fade * step(v_seed * 0.9, level + 0.05);
		col = s.rgb * s.a * on;
		alpha = s.a * 0.92 * on;
	} else if (v_kind < 4.5) {
		vec4 s = silk(v_p * vec2(1.0, 1.0), t * 1.2, v_seed);
		float on = step(v_seed * 0.8, level + 0.05);
		col = s.rgb * s.a * on;
		alpha = s.a * 0.95 * on;
	} else if (v_kind < 5.5) {
		vec2 p = v_p;
		float side = sign(p.x);
		p.x = abs(p.x);
		float r = length(p - vec2(0.1, 0.0));
		float a = atan(p.x - 0.1, p.y);
		float span = smoothstep(0.12, 0.5, a) * smoothstep(2.8, 2.0, a);
		float reach = 1.72 * (1.0 - 0.36 * pow(clamp((a - 0.4) / 2.2, 0.0, 1.0), 1.4)) + 0.1 * sin(a * 6.0 - t * 1.7);
		float flow = pow(0.5 + 0.5 * sin(a * 19.0 + sin(r * 2.4 - t * 1.6) * 1.3), 1.3);
		float out_r = clamp(r / reach, 0.0, 1.3);
		float veil = span * (0.35 + 0.65 * flow) * smoothstep(1.2, 0.7, out_r);
		vec3 hue = mix(color.rgb, second.rgb, smoothstep(0.62, 0.95, out_r + 0.12 * sin(a * 5.0 + t)));
		vec2 fall = p + vec2(0.05 * sin(t + p.y * 4.0) * side, t * 0.16);
		float zone = span * smoothstep(1.35, 0.95, out_r);
		float st = (stars(fall, 5.5, t) + stars(fall * 1.7 + 3.0, 5.5, t * 1.3) * 0.7) * zone;
		// A glint on every veil's end.
		float k = floor((a - 0.45) / 0.33 + 0.5);
		float ka = k * 0.33 + 0.45;
		float kr = 1.72 * (1.0 - 0.36 * pow(clamp((ka - 0.4) / 2.2, 0.0, 1.0), 1.4));
		vec2 tip = vec2(0.1, 0.0) + vec2(sin(ka), cos(ka)) * kr * 0.97;
		float gl = l_glint((p - tip) * 4.2) * step(0.0, k) * step(k, 6.0) * (0.35 + 0.65 * pow(max(sin(t * 1.7 + k * 2.3), 0.0), 2.0));
		float on = 0.5 + 0.5 * level;
		float core = clamp(st + gl, 0.0, 1.0);
		col = mix(mix(hue, vec3(1.0), 0.22) * veil * 0.95, vec3(1.0), core) * on;
		alpha = mix(veil * 0.72, 1.0, core) * on;
	} else {
		float g = l_glint(v_p) * smoothstep(1.0, 0.6, length(v_p)) * v_fade;
		col = mix(second.rgb, vec3(1.0), 0.65) * g;
		alpha = clamp(g * 0.75, 0.0, 1.0);
	}
	ALBEDO = col * energy;
	ALPHA = clamp(alpha * energy, 0.0, 1.0);
}
