shader_type spatial;
// Aura look 2 · เปลววิญญาณ (AuraLook): a living toon flame in the class's two colours.
//   kind 0  the burning ring on the ground
//   kind 1  the great flame standing behind the hero, crisp in three tones (from +12 on)
//   kind 2  embers shooting up
//   kind 3  the weapon's fire: a card along the weapon, behind it (UV2 half width, length)
//   kind 4  little flames standing round the ring
//   kind 5  flame wings behind the real pair
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

#include "res://shaders/enhance_god.gdshaderinc"
#include "res://shaders/aura_look.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0, 0.3, 0.1, 1.0);
uniform vec4 second : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform float level = 1.0;
uniform float motif = 0.0;
uniform float points = 8.0;
uniform float energy = 1.0;

varying flat float v_kind;
varying vec2 v_p;
varying flat float v_seed;
varying float v_fade;
varying flat float v_long;

void vertex() {
	v_kind = floor(COLOR.r * 8.0 + 0.5);
	v_seed = COLOR.g;
	v_fade = 1.0;
	v_long = UV2.y;
	v_p = (UV - 0.5) * UV2;
	if (v_kind > 4.5) {
		POSITION = l_behind(PROJECTION_MATRIX, (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, 1.8);
	} else if (v_kind < 0.5) {
		POSITION = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	} else if (v_kind < 1.5) {
		vec2 off = (UV - 0.5) * UV2;
		v_p = off + vec2(0.0, VERTEX.y);
		POSITION = l_behind(PROJECTION_MATRIX, g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.0, true), 1.9);
	} else if (v_kind < 2.5) {
		float u = fract(TIME * (0.38 + 0.2 * v_seed) + v_seed * 7.0);
		float a = v_seed * TAU * 7.0 + sin(TIME * 0.7 + v_seed * 30.0) * 0.4;
		float r = 0.62 + 0.36 * fract(v_seed * 13.0);
		vec3 at = vec3(sin(a) * r, 0.1 + u * 2.6, cos(a) * r);
		v_fade = smoothstep(0.0, 0.1, u) * smoothstep(1.0, 0.5, u) * g_face_guard(MODEL_MATRIX, INV_VIEW_MATRIX, at);
		vec2 off = (UV - 0.5) * UV2 * (1.0 - 0.5 * u);
		v_p = (UV - 0.5) * 2.0;
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, at, off, 0.0, false), 1.0);
	} else if (v_kind < 3.5) {
		// Turned to the camera round the weapon's own axis (+Y), a hand behind it.
		vec3 v = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
		vec3 axis = (MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		float s = length(axis);
		vec3 side = normalize(cross(axis, v) + vec3(0.0001, 0.0, 0.0));
		// Its hot side is always the one that faces the sky.
		vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
		float lean = dot(side, up);
		v_fade = lean;
		v += side * (UV.x - 0.5) * 2.0 * UV2.x * s;
		v_p = vec2((UV.x - 0.5) * 2.0, UV.y);
		POSITION = l_behind(PROJECTION_MATRIX, v, 0.3);
	} else {
		vec2 off = (UV - vec2(0.5, 0.0)) * UV2;
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		vec2 out_dir = normalize((MODEL_MATRIX * vec4(VERTEX, 0.0)).xz);
		vec2 to_cam = normalize(INV_VIEW_MATRIX[3].xz - MODEL_MATRIX[3].xz);
		v_fade = 1.0 - 0.55 * smoothstep(0.2, 0.9, dot(out_dir, to_cam));
		off.y *= v_fade;
		v_p = vec2((UV.x - 0.5) * 2.0, UV.y);
		POSITION = PROJECTION_MATRIX * vec4(g_card(MODEL_MATRIX, VIEW_MATRIX, INV_VIEW_MATRIX, VERTEX, off, 0.0, true), 1.0);
	}
}

// Three crisp tones of fire by how hot [f] is.
vec4 fire(float f) {
	float w = max(fwidth(f), 0.002) * 1.2;
	float body = smoothstep(0.0, w, f);
	float mid = smoothstep(0.24, 0.24 + w, f);
	float hot = smoothstep(0.6, 0.6 + w, f);
	vec3 rim = color.rgb * mix(0.62, 0.95, smoothstep(0.0, 0.24, f));
	vec3 c = mix(rim, mix(color.rgb, second.rgb, 0.62), mid);
	c = mix(c, mix(second.rgb, vec3(1.0), 0.6), hot);
	return vec4(c, body);
}

void fragment() {
	float t = TIME;
	vec3 col = vec3(0.0);
	float alpha = 0.0;
	if (v_kind < 0.5) {
		vec2 p = v_p;
		float r = length(p);
		float a = atan(p.x, p.y);
		float wob = l_fbm(vec2(a * 3.0 + sin(a * 2.0), r * 4.0 - t * 1.1)) + 0.12 * sin(a * points + t);
		float ring = 0.62 - abs(r - 0.98) * (r > 0.98 ? 3.6 : 4.6) + (wob - 0.55) * 1.1;
		vec4 f = fire(ring * 0.85);
		float disc = smoothstep(1.12, 0.7, r) * 0.42;
		float glow = exp(-abs(r - 1.0) * 5.0) * 0.4;
		col = color.rgb * color.rgb * 0.4 * disc + color.rgb * glow;
		alpha = disc * 0.7 + glow * 0.4;
		float edge = smoothstep(1.45, 1.2, r);
		col = mix(col, f.rgb, f.a * 0.96) * edge;
		alpha = mix(alpha, 1.0, f.a * 0.96) * edge;
	} else if (v_kind < 1.5) {
		vec2 p = v_p;
		float tall = mix(0.62, 1.0, level);
		float h = clamp(p.y / 3.1, 0.0, 1.0);
		vec2 q = p;
		q.x += (g_noise(vec2(p.y * 1.7 - t * 2.0, 3.0)) - 0.5) * 0.42 * h;
		// The flame hugs the body low down and runs out in tongues above it.
		float d = max(g_body(vec2(q.x * (0.82 + 0.5 * h), min(q.y, 1.3 + (q.y - 1.3) * 0.42 / tall))), 0.0);
		float n = l_fbm(vec2(q.x * 3.6, p.y * 1.5 - t * 2.5));
		float tongue = g_noise(vec2(q.x * 7.5 + 11.0, p.y * 1.9 - t * 3.6));
		float f = 0.56 - d / mix(0.28, 0.46, level) + (n - 0.5) * 1.15 + (tongue - 0.5) * 0.55 * h;
		vec2 e = smoothstep(vec2(0.5), vec2(0.4), abs(UV - 0.5));
		f -= (1.0 - e.x * e.y) * 2.0;
		vec4 c = fire(f);
		float bloom = exp(-d * 2.6) * 0.34 * e.x * e.y;
		col = mix(color.rgb * bloom, c.rgb, c.a * 0.93);
		alpha = mix(bloom * 0.5, 0.96, c.a * 0.93);
		float on = smoothstep(0.35, 0.42, level);
		col *= on;
		alpha *= on;
	} else if (v_kind < 2.5) {
		float d = l_motif(v_p * vec2(1.3, 1.1), motif);
		float f = l_fill(d);
		float halo = exp(-max(d, 0.0) * 4.0) * 0.3 * smoothstep(1.0, 0.6, length(v_p));
		col = mix(color.rgb * halo, mix(second.rgb, vec3(1.0), 0.35), f) * v_fade;
		alpha = mix(halo * 0.5, 1.0, f) * v_fade;
		float on = step(v_seed, 0.25 + 0.75 * level);
		col *= on;
		alpha *= on;
	} else if (v_kind < 3.5) {
		float up = v_p.x * sign(v_fade);
		float y = v_p.y;
		float len = v_long;
		float n = l_fbm(vec2(y * len * 5.0 - t * 2.4, up * 1.4 - t * 1.7));
		// A level blade burns upwards; an upright staff burns on both sides alike.
		float reach = mix(0.55, 1.0, level) * mix(0.85, up > 0.0 ? 1.0 : 0.5, smoothstep(0.1, 0.5, abs(v_fade))) * (0.6 + 0.55 * y);
		float f = 0.78 - abs(up) / max(reach, 0.05) + (n - 0.5) * 1.3;
		f -= smoothstep(0.88, 1.0, y) * 1.2 + smoothstep(0.1, 0.0, y) * 1.2;
		vec4 c = fire(f);
		float bloom = exp(-abs(up) * 3.2) * 0.4 * smoothstep(0.0, 0.12, y) * smoothstep(1.0, 0.85, y);
		col = mix(color.rgb * bloom, c.rgb, c.a * 0.94);
		alpha = mix(bloom * 0.5, 0.95, c.a * 0.94);
	} else if (v_kind < 4.5) {
		float n = g_noise(vec2(v_p.x * 2.0 + v_seed * 30.0, v_p.y * 2.0 - t * 3.4));
		float x = v_p.x + (n - 0.5) * 0.9 * v_p.y;
		float f = 0.72 - abs(x) * (0.9 + 1.6 * v_p.y) - v_p.y * 0.75 + (n - 0.5) * 0.5;
		f -= smoothstep(0.8, 1.0, abs(v_p.x)) + smoothstep(0.85, 1.0, v_p.y);
		vec4 c = fire(f);
		col = c.rgb * c.a * 0.95;
		alpha = c.a * 0.95;
	} else {
		vec2 p = v_p;
		p.x = abs(p.x) - 0.1;
		float r = length(p);
		float a = atan(p.x, p.y);
		// Feather tongues fanned from the shoulder; each burns at its own pace.
		float n = 7.0;
		float u = (a - 0.35) / 2.25 * (n - 1.0);
		float f = -1.0;
		for (int s = -1; s < 2; s++) {
			float k = clamp(floor(u + 0.5) + float(s), 0.0, n - 1.0);
			float ka = 0.35 + 2.25 * k / (n - 1.0);
			float len = 1.78 * (1.0 - 0.5 * pow(k / (n - 1.0), 1.2)) * (0.92 + 0.1 * sin(t * 3.0 + k * 2.1));
			vec2 q = l_rot(ka) * p;
			q.x += 0.16 * q.y * q.y + (g_noise(vec2(q.y * 3.0 - t * 3.2, k * 5.0)) - 0.5) * 0.24 * q.y;
			float y = q.y / len;
			f = max(f, 0.62 - abs(q.x) / (0.24 * max(1.05 - 0.8 * y, 0.12)) * 0.5 - smoothstep(0.35, 1.0, y) * 0.95 - step(y, 0.0));
		}
		f += (l_fbm(vec2(a * 3.5, r * 2.6 - t * 2.8)) - 0.5) * 0.75;
		f -= smoothstep(0.22, 0.05, r);
		vec4 c = fire(f * 0.85);
		float bloom = exp(-max(-f, 0.0) * 3.0) * 0.3 * smoothstep(1.95, 1.2, r);
		float on = 0.5 + 0.5 * level;
		col = mix(color.rgb * bloom, c.rgb, c.a * 0.9) * on;
		alpha = mix(bloom * 0.5, 0.92, c.a * 0.9) * on;
	}
	ALBEDO = col * energy;
	ALPHA = clamp(alpha * energy, 0.0, 1.0);
}
