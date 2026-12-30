shader_type spatial;
// The fire phoenix (combat/chatur_ult/_fire_phoenix.gd): red-gold spirit glass, every feather
// drawn with a bright gold edge over deep crimson shade; its primaries are swords, its tail's
// plumes end in a flame eye. One mesh, one draw. It writes depth, so it never blends over
// itself; what burns away goes from the edges of a noise that glows.
render_mode unshaded, cull_back, depth_draw_always, blend_mix, shadows_disabled, fog_disabled;
#include "fire_phoenix.gdshaderinc"
uniform vec4 night : source_color = vec4(0.2, 0.012, 0.04, 1.0);
uniform vec4 crimson : source_color = vec4(0.58, 0.02, 0.07, 1.0);
uniform vec4 scarlet : source_color = vec4(0.9, 0.13, 0.06, 1.0);
uniform vec4 flame : source_color = vec4(1.0, 0.5, 0.08, 1.0);
uniform vec4 gold : source_color = vec4(1.0, 0.8, 0.3, 1.0);
uniform vec4 pale : source_color = vec4(1.0, 0.96, 0.76, 1.0);
// How much one sees through the feathers.
uniform float glass : hint_range(0.0, 1.0) = 0.12;
varying flat float part;
varying vec3 where;
// A plume: metres across it, metres from its tip.
varying vec2 spot;

void vertex() {
	part = floor(COLOR.g * 16.0 + 0.5);
	float kind = floor(COLOR.b * 8.0 + 0.5);
	spot = kind < 2.5 ? vec2(VERTEX.x, CUSTOM0.w - VERTEX.z) : CUSTOM1.xy;
	where = VERTEX + vec3(kind * 3.1, 0.0, kind * 1.7);
	VERTEX = lay(VERTEX, NORMAL, CUSTOM0, CUSTOM1, kind, CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz);
}

// A drawn line is a pixel wide at least: on a feather only a few pixels across (w: how much of
// it one pixel is) it pales, or far away the bird would be all lines.
float far_off(float w) {
	return clamp(0.17 / w, 0.0, 1.0);
}

// Deep crimson at 0, through scarlet and flame, gold at 1.
vec3 heat(float t) {
	vec3 c = mix(night.rgb, crimson.rgb, smoothstep(0.0, 0.3, t));
	c = mix(c, scarlet.rgb, smoothstep(0.32, 0.6, t));
	c = mix(c, flame.rgb, smoothstep(0.58, 0.82, t));
	return mix(c, gold.rgb, smoothstep(0.8, 1.0, t));
}

// Half the width of a plume's flame eye, t (0..1) of the way through it.
float eye_edge(float t) {
	return 0.045 + 0.56 * smoothstep(0.0, 0.46, t) * pow(max(1.0 - t, 0.0), 0.8) - 0.045 * t;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float facing = clamp(dot(n, normalize(VIEW)), 0.0, 1.0);
	vec3 sun = normalize((VIEW_MATRIX * vec4(0.3, 0.85, 0.35, 0.0)).xyz);
	float lit = dot(n, sun) * 0.5 + 0.5;
	float band = smoothstep(0.4, 0.47, lit) * 0.6 + smoothstep(0.76, 0.83, lit) * 0.4;
	float tone = COLOR.r;
	vec3 col;
	float a = 1.0;
	float edge = 0.0;
	if (part < 0.5) {
		// Plumage: pointed scales, each over the one behind it. UV.x counts them to the tail, UV.y round.
		float row = floor(UV.x);
		float x = UV.x - row;
		float px = max(fwidth(UV.x), fwidth(UV.y));
		float shift = mod(row, 2.0) * 0.5;
		float y = abs(fract(UV.y + 0.5 - shift) - 0.5);
		float wide = 0.57 * pow(max(1.0 - pow(x, 1.7), 0.0), 0.72);
		float over = step(y, wide);
		float t = over > 0.5 ? 0.5 + x * 0.5 : x * 0.42;
		float d = abs(wide - y);
		edge = (1.0 - smoothstep(0.05 + px * 0.4, 0.05 + px * 1.6, d)) * step(y, wide + 0.02) * far_off(px * 1.4);
		col = heat(clamp(tone * 0.62 + (t - 0.55) * 0.55 + (band - 0.45) * 0.34, 0.03, 1.0));
		col = mix(col, flame.rgb, smoothstep(0.6, 0.95, 1.0 - facing) * 0.6);
		a = 1.0 - glass;
	} else if (part < 1.5) {
		// Gold: beak, legs, the swords' guards.
		col = mix(scarlet.rgb * 0.75, flame.rgb, smoothstep(0.0, 0.4, band + tone * 0.2));
		col = mix(col, gold.rgb, smoothstep(0.35, 0.75, band * 0.75 + tone * 0.35));
		col = mix(col, pale.rgb, smoothstep(0.86, 0.97, lit) * 0.8);
		edge = smoothstep(0.7, 0.9, 1.0 - facing) * 0.6;
	} else if (part < 2.5) {
		// A feather: UV.x 0 on its edges and 1 on its shaft, UV.y root to tip.
		float w = max(fwidth(UV.x), 0.0001);
		edge = (1.0 - smoothstep(0.07, 0.07 + w * 1.2, UV.x - w * 0.8)) * far_off(w) * smoothstep(0.1, 0.5, UV.y);
		float shaft = smoothstep(0.88 - w * 0.6, 0.96, UV.x) * (1.0 - UV.y) * smoothstep(0.15, 0.4, UV.y) * far_off(w);
		float t = tone * 0.72 + (UV.y - 0.6) * 0.56 + (band - 0.45) * 0.3;
		col = heat(clamp(t, 0.1, 1.0));
		col = mix(col, gold.rgb, shaft * 0.5);
		a = 1.0 - glass * (1.0 - edge);
	} else if (part < 3.5) {
		// A sword: UV as a feather's, but ground steel: one flat lit and one in shade, meeting in
		// a bright ridge; light runs down it to a hot point.
		float w = max(fwidth(UV.x), 0.0001);
		edge = (1.0 - smoothstep(0.12, 0.12 + w * 1.2, UV.x - w * 0.8)) * far_off(w * 0.7);
		float ridge = smoothstep(0.9 - w, 0.97 - w * 0.3, UV.x) * far_off(w * 0.8);
		float run = smoothstep(0.88, 1.0, sin(UV.y * 4.0 - now.y * 6.0 + tone * 9.0));
		float t = mix(0.22, 0.68, COLOR.a) + UV.y * 0.22 + (band - 0.5) * 0.16 + run * 0.16 - (1.0 - smoothstep(0.0, 0.16, UV.y)) * 0.2;
		col = heat(clamp(t, 0.05, 1.0));
		col = mix(col, mix(gold.rgb, pale.rgb, 0.5), COLOR.a * smoothstep(0.45, 1.0, UV.y) * 0.45);
		col = mix(col, mix(gold.rgb, pale.rgb, 0.5 + 0.5 * UV.y), ridge);
		a = 1.0 - glass * 0.5 * (1.0 - edge);
	} else if (part < 4.5) {
		// A plume (COLOR.a: its size, 1 the tail's; the crest's have no barbs): UV.x across
		// (-1..1), barbs swept back along the shaft, then the eye: a flame, a gold ring, a dark
		// one, fire, and a heart of light.
		float big = COLOR.a;
		float x = abs(spot.x) / big;
		float d = spot.y / big;
		float px = max(fwidth(spot.x), fwidth(spot.y)) / big;
		if (d > 1.5) {
			float w = max(fwidth(UV.x), 0.0001);
			float u = abs(UV.x);
			float far = 1.0;
			float tooth = 0.4;
			if (big > 0.9) {
				tooth = fract(-d * 2.6 - u * 1.4);
				far = mix(0.56, 1.0, tooth);
			}
			float cut = far - u;
			a = smoothstep(-w * 0.6, w * 0.6, cut);
			edge = (1.0 - smoothstep(0.09, 0.09 + w * 1.4, cut - w * 0.5)) * far_off(w * 0.8);
			float shaft = (1.0 - smoothstep(0.09, 0.09 + w * 1.4, u)) * far_off(w * 0.7);
			col = heat(clamp(tone * 0.66 + tooth * 0.34 - u * 0.3 - min(d - 1.5, 5.0) * 0.035 + (band - 0.4) * 0.2, 0.08, 0.95));
			col = mix(col, mix(gold.rgb, pale.rgb, 0.35), shaft);
		} else {
			float t = 1.0 - d / 1.5;
			float cut = eye_edge(t) - x;
			a = smoothstep(-px * 0.6, px * 0.6, cut);
			edge = (1.0 - smoothstep(0.028, 0.028 + px * 1.3, cut - px * 0.5)) * far_off(px * 3.0);
			float r = length(vec2(x, (d - 0.86) * 0.72));
			col = heat(0.56 + 0.3 * t);
			col = mix(col, gold.rgb, 1.0 - smoothstep(0.255, 0.255 + px * 1.3, r));
			col = mix(col, night.rgb, 1.0 - smoothstep(0.215, 0.215 + px * 1.3, r));
			col = mix(col, scarlet.rgb, 1.0 - smoothstep(0.165, 0.165 + px * 1.3, r));
			r = length(vec2(x, (d - 0.92) * 0.72));
			col = mix(col, gold.rgb, 1.0 - smoothstep(0.1, 0.1 + px * 1.3, r));
			col = mix(col, pale.rgb, 1.0 - smoothstep(0.05, 0.05 + px * 1.3, r));
		}
	} else {
		// Pure light and its dark: the eyes and the lines round them (tone 0 dark, 1 light).
		col = mix(night.rgb * 0.5, scarlet.rgb, smoothstep(0.0, 0.3, tone));
		col = mix(col, mix(gold.rgb, pale.rgb, tone), smoothstep(0.4, 0.7, tone));
	}
	col = mix(col, mix(gold.rgb, pale.rgb, 0.45 + 0.4 * band), edge);
	// Burning away: embers eat it from the feathers' grain, edged with light.
	if (now.w > 0.0) {
		float left = grain(where.xz * 3.6 + where.y * 2.3) * 0.75 + grain(where.zx * 9.0) * 0.25 - now.w * 1.25 + 0.12;
		col = mix(col, flame.rgb, 1.0 - smoothstep(0.1, 0.2, left));
		col = mix(col, mix(gold.rgb, pale.rgb, 0.5), 1.0 - smoothstep(0.02, 0.08, left));
		a *= smoothstep(-0.02, 0.02, left);
	}
	if (a < 0.03) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
