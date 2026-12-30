// The paint of the Lancer's four-armed war god: cartoon gold, blue enamel with gold vines,
// crimson cloth, a pale mask with burning eyes, four spear heads of fire, ice, lightning and
// light. Unshaded, under a key light fixed to the view, so it reads on every map.
// UV2.x what it is made of (_war_god_body.gd): 0 cloth, 1 metal, 2 enamel, 3 the face,
// 4 fire, 5 ice, 6 lightning, 7 light, 8 a jewel, 9 the suit. COLOR.a: shade in crevices.
#include "res://shaders/war_god_pose.gdshaderinc"
// How far each spear is kindled: fire, ice, lightning, light.
uniform vec4 kindle = vec4(1.0);
// The armour itself glowing (the change, the held breath, the break-up), and its colour.
uniform float glow = 0.0;
uniform vec4 glow_tint : source_color = vec4(1.0, 0.86, 0.5, 1.0);
// 1: ornament and mask in full; 0: flat fields (a phone's low quality).
uniform float detail = 1.0;
varying vec3 v_rest;
varying vec2 v_what;

float wg_hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float wg_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(wg_hash(i), wg_hash(i + vec2(1.0, 0.0)), f.x), mix(wg_hash(i + vec2(0.0, 1.0)), wg_hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_rest = VERTEX;
	v_what = UV2;
	vec3 p = VERTEX;
	vec3 n = NORMAL;
	wg_pose(p, n, CUSTOM0, CUSTOM1);
	VERTEX = p;
	NORMAL = n;
}

float wg_fill(float d, float w) { return 1.0 - smoothstep(-w, w, d); }

// An almond with pointed ends round c, tilted up to the temple.
float wg_almond(vec2 p, vec2 c, vec2 half_, float tilt) {
	vec2 e = p - c;
	float cs = cos(tilt);
	float sn = sin(tilt);
	e = vec2(e.x * cs + e.y * sn, e.y * cs - e.x * sn);
	float k = clamp(1.0 - pow(abs(e.x) / half_.x, 2.0), 0.0, 1.0);
	return max(abs(e.y) - half_.y * k, abs(e.x) - half_.x);
}

// The mask: long eyes full of light, gold brows, a straight mouth, a gold line down the
// cheeks. lit: how much of it shines by itself.
vec3 wg_mask(vec2 uv, vec3 c, inout float lit) {
	float w = (fwidth(uv.x) + fwidth(uv.y)) * 0.5 + 0.004;
	vec2 q = vec2(abs(uv.x), uv.y);
	vec3 gold = vec3(0.86, 0.42, 0.04);
	vec3 ink = vec3(0.09, 0.03, 0.09);
	// Cheek lines sweeping down from the eye's outer corner.
	float line = abs(q.x - 0.5 - 0.1 * sin((q.y + 0.2) * 3.0)) - 0.02 * smoothstep(-0.75, -0.3, q.y);
	c = mix(c, gold, wg_fill(line, w) * step(q.y, -0.06) * step(-0.72, q.y));
	float chin = max(abs(q.x) - 0.05 * smoothstep(-0.98, -0.66, q.y), abs(q.y + 0.8) - 0.14);
	c = mix(c, gold, wg_fill(chin, w));
	// Brows: long wings of gold with a dark hem.
	float by = 0.27 + 0.42 * q.x - 0.32 * q.x * q.x;
	float bw = 0.052 * smoothstep(0.75, 0.3, q.x) * smoothstep(0.03, 0.14, q.x) + 0.004;
	float brow = max(abs(q.y - by) - bw, abs(q.x - 0.39) - 0.34);
	c = mix(c, ink, wg_fill(brow - 0.025, w));
	c = mix(c, gold * 1.05, wg_fill(brow, w));
	// Eyes.
	float eye = wg_almond(q, vec2(0.34, 0.06), vec2(0.24, 0.1), 0.24);
	c = mix(c, ink, wg_fill(eye - 0.045, w));
	vec3 fire = mix(vec3(0.12, 0.62, 1.0), vec3(1.0), smoothstep(0.0, 0.07, -eye));
	float in_eye = wg_fill(eye, w);
	c = mix(c, fire, in_eye);
	lit = max(lit, in_eye);
	// The nose's shade and a firm mouth.
	float nose = max(abs(q.x - 0.065 - 0.03 * smoothstep(0.1, -0.2, q.y)) - 0.01, abs(q.y + 0.08) - 0.13);
	c = mix(c, c * vec3(0.72, 0.5, 0.5), wg_fill(nose, w) * 0.8);
	float my = -0.46 + 0.1 * q.x * q.x * 6.0 - 0.02 * smoothstep(0.08, 0.0, q.x);
	float lips = max(abs(q.y - my) - 0.034 * smoothstep(0.24, 0.02, q.x), q.x - 0.22);
	c = mix(c, vec3(0.62, 0.09, 0.1), wg_fill(lips - 0.012, w));
	c = mix(c, ink, wg_fill(max(abs(q.y - my) - 0.008, q.x - 0.21), w));
	return c;
}

// Gold vines on enamel: curling leaves mirrored about the plate's middle (uv in metres).
float wg_vine(vec2 uv) {
	vec2 p = vec2(abs(uv.x), uv.y * 3.4);
	float cell = fract(p.y) - 0.5;
	float bow = p.x * 5.2;
	float leaf = abs(cell + bow * 0.55 - 0.1) - 0.13 * (1.0 - bow);
	float vein = abs(cell * 0.3 - (p.x - 0.045)) - 0.01;
	float stem = p.x - 0.012;
	float w = fwidth(p.y) * 0.8 + 0.02;
	float a = wg_fill(leaf, w) * step(0.02, p.x) * step(bow, 1.0);
	return max(a, wg_fill(stem, fwidth(p.x) + 0.004)) * (1.0 - smoothstep(0.35, 0.8, w));
}

vec3 wg_paint(vec3 N, vec3 V, vec2 uv, vec4 tone, vec2 frag) {
	int kind = int(v_what.x + 0.5);
	vec3 L = normalize(vec3(-0.42, 0.72, 0.55));
	float nl = dot(N, L);
	float nv = clamp(dot(N, V), 0.0, 1.0);
	float fres = smoothstep(0.55, 0.95, 1.0 - nv);
	vec3 base = tone.rgb;
	vec3 col;
	float lit = 0.0;
	if (kind == 1) {
		// Gold: three hard steps and a streak of sky in it.
		vec3 dark = base * vec3(0.66, 0.42, 0.22);
		vec3 high = mix(base, vec3(1.0, 0.92, 0.55), 0.6);
		col = mix(dark, base, smoothstep(-0.12, 0.02, nl));
		col = mix(col, high, smoothstep(0.52, 0.62, nl) * 0.75);
		vec3 r = reflect(-V, N);
		float streak = smoothstep(0.55, 0.62, r.y) * (1.0 - smoothstep(0.74, 0.8, r.y));
		col = mix(col, vec3(1.0, 0.95, 0.76), streak * 0.5);
		col = mix(col, dark, smoothstep(-0.45, -0.8, r.y) * 0.35);
		col *= mix(0.76, 1.0, smoothstep(0.65, 1.0, tone.a));
	} else if (kind == 2) {
		// Enamel: deep, wet, with vines of gold.
		vec3 dark = base * vec3(0.3, 0.3, 0.48);
		col = mix(dark, base, smoothstep(-0.2, 0.0, nl) * 0.75 + smoothstep(0.45, 0.6, nl) * 0.25);
		col = mix(col, base + vec3(0.1, 0.22, 0.3), smoothstep(0.6, 0.72, nl) * 0.5);
		col *= mix(0.55, 1.0, smoothstep(0.65, 1.0, tone.a));
		if (detail > 0.5 && v_what.y < 0.5) {
			vec3 gold = mix(vec3(0.62, 0.27, 0.03), vec3(1.0, 0.68, 0.2), smoothstep(-0.1, 0.35, nl));
			col = mix(col, gold, wg_vine(uv) * 0.85);
		}
		float s = max(dot(N, normalize(L + V)), 0.0);
		col = mix(col, vec3(1.0), smoothstep(0.975, 0.985, s) * 0.8);
	} else if (kind == 3) {
		vec3 dark = base * vec3(0.72, 0.5, 0.52);
		vec3 skin = mix(dark, base, smoothstep(-0.05, 0.12, nl));
		col = detail > 0.5 ? wg_mask(uv, skin, lit) : skin;
		col = mix(col, vec3(0.12, 0.62, 1.0), 0.0);
	} else if (kind == 0) {
		vec3 dark = base * vec3(0.42, 0.3, 0.42);
		float fold = 0.5 + 0.5 * sin(uv.x * 26.0 + uv.y * 2.0);
		col = mix(dark, base, smoothstep(-0.15, 0.1, nl + (fold - 0.5) * 0.3));
		col = mix(col, base + vec3(0.18, 0.08, 0.05), smoothstep(0.5, 0.7, nl) * 0.6);
		col *= mix(0.7, 1.0, smoothstep(0.65, 1.0, tone.a));
	} else if (kind == 9) {
		col = mix(base * 0.5, base * 1.5, smoothstep(0.0, 0.2, nl));
		col += vec3(0.1, 0.16, 0.42) * fres;
	} else if (kind == 8) {
		col = mix(base, vec3(1.0), smoothstep(0.35, 0.95, nv) * 0.6 + 0.1);
		col = mix(col, base * 0.55, fres);
		lit = 0.8;
	} else {
		// The spear heads. Unkindled they are dull metal.
		vec3 cold = mix(vec3(0.16, 0.13, 0.2), vec3(0.5, 0.47, 0.55), smoothstep(-0.1, 0.4, nl));
		float on;
		if (kind == 4) {
			on = kindle.x;
			float n = wg_noise(vec2(uv.x * 2.2, uv.y * 6.0 - age * 4.5)) * 0.6 + wg_noise(vec2(uv.x * 5.0 + 3.0, uv.y * 13.0 - age * 8.0)) * 0.4;
			float h = clamp(uv.x * 0.9 + (n - 0.5) * 0.7 + 0.1 - uv.y * 0.12, 0.0, 1.0);
			col = mix(vec3(0.78, 0.03, 0.0), vec3(1.0, 0.24, 0.01), smoothstep(0.0, 0.35, h));
			col = mix(col, vec3(1.0, 0.62, 0.06), smoothstep(0.35, 0.65, h));
			col = mix(col, vec3(1.0, 0.95, 0.62), smoothstep(0.7, 1.0, h));
		} else if (kind == 5) {
			on = kindle.y;
			vec3 deep = vec3(0.03, 0.3, 0.72);
			col = mix(deep, vec3(0.22, 0.72, 0.98), smoothstep(0.3, 0.55, uv.x));
			col = mix(col, vec3(0.78, 0.97, 1.0), smoothstep(0.7, 0.9, uv.x));
			col = mix(col, vec3(0.9, 1.0, 1.0), smoothstep(0.55, 1.0, uv.y) * 0.55);
			// A cold vein drifting up inside it.
			float vein = abs(wg_noise(v_rest.xz * 3.0 + vec2(uv.x * 4.0, age * 0.3)) - 0.5);
			col += vec3(0.25, 0.4, 0.45) * (1.0 - smoothstep(0.0, 0.05, vein)) * 0.6;
			col = mix(col, vec3(1.0), smoothstep(0.93, 0.97, dot(N, normalize(L + V))) * 0.8);
		} else if (kind == 6) {
			on = kindle.z;
			float flick = 0.75 + 0.25 * step(0.4, wg_noise(vec2(age * 24.0, uv.y * 3.0)));
			col = mix(vec3(0.2, 0.03, 0.72), vec3(0.42, 0.16, 1.0), smoothstep(0.0, 0.3, uv.x));
			col = mix(col, vec3(0.97, 0.9, 1.0) * flick, smoothstep(0.42, 0.75, uv.x));
		} else {
			on = kindle.w;
			col = mix(vec3(1.0, 0.56, 0.08), vec3(1.0, 0.86, 0.42), smoothstep(0.0, 0.3, uv.x));
			col = mix(col, vec3(1.0, 0.99, 0.9), smoothstep(0.25, 0.7, uv.x + uv.y * 0.15));
			col *= mix(0.82, 1.0, smoothstep(-0.3, 0.2, nl));
		}
		col = mix(cold, col, clamp(on, 0.0, 1.0));
		col = mix(col, vec3(1.0, 0.98, 0.92), clamp(on - 1.0, 0.0, 1.0) * 0.5);
		lit = on;
	}
	// A rim of light on its sky side: it stands out from any ground.
	col += vec3(1.0, 0.86, 0.6) * fres * (1.0 - lit) * smoothstep(-0.1, 0.6, N.y) * 0.3;
	float g = glow * (1.0 - lit * 0.6);
	col = mix(col, glow_tint.rgb * (1.0 + 0.4 * fres) + vec3(0.0, 0.08, 0.06), clamp(g * (0.42 + 0.58 * fres), 0.0, 0.92));
	return col;
}
