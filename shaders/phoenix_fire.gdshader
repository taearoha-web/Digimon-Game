shader_type spatial;
// The phoenix's fire on the field (combat/chatur_ult/_phoenix_stage.gd). Mixed, never added:
// drawn flames in their own crimson and gold, over ground they darken, read in full daylight
// and can not whiten the picture.
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix, shadows_disabled, fog_disabled;
#include "phoenix_heat.gdshaderinc"
// GROUND: a square on the ground, UV in metres from its middle: the dark the fire throws round
//   it, the ring the tail has burnt, the line of the cut.
// CRACK: ribbons on the ground (UV.x across -1..1, UV.y metres from the sword): the earth split
//   in the shape of two wings.
// WALL: standing strips (UV.x metres along, UV.y 0 foot .. 1 top; COLOR.r when it takes fire,
//   0..1 of lit, COLOR.g its height).
// CARD: one quad an instance, towards the camera: a sword's strike, then the flame at its foot
//   (INSTANCE_CUSTOM: when it struck, when it goes out, its seed, its size).
// FEATHER: quads that fall (VERTEX where from, UV the quad, UV2 delay and size, COLOR its dice).
uniform int mode = 0;
const int GROUND = 0;
const int CRACK = 1;
const int WALL = 2;
const int CARD = 3;
const int FEATHER = 4;
uniform float clock = 0.0;
uniform float fade = 1.0;
// How far it has come: metres (CRACK), or a share of the whole way (GROUND's ring, WALL).
uniform float lit = 0.0;
// How much has gone out again, 0..1.
uniform float spent = 0.0;
// GROUND: xy the ring's middle from the square's, z its radius, w how dark.
uniform vec4 ring = vec4(0.0, 0.0, 6.0, 0.5);
// GROUND: the ring's angle where the bird joins it and how far round it goes (radians); the
// cut's line: how far over it lies, and how brightly it burns.
uniform vec4 lay = vec4(0.0, 6.283, 0.0, 0.0);
// WALL: metres high.
uniform float tall = 2.0;
varying vec2 at;
varying flat vec4 own;

void vertex() {
	at = UV;
	own = COLOR;
	if (mode == WALL) {
		// It leaps up as the fire reaches it, then burns lower.
		float since = (lit - COLOR.r) * 6.0;
		float up = smoothstep(0.0, 0.35, since) * (1.0 + 0.55 * exp(-since * 1.6)) * (1.0 - spent);
		VERTEX.y += UV.y * tall * COLOR.g * up;
		own.b = up;
	} else if (mode == CARD) {
		own = INSTANCE_CUSTOM;
		float since = clock - own.x;
		float up = step(0.0, since) * (1.0 - smoothstep(own.y, own.y + 0.35, clock));
		float splash = exp(-since * 5.0);
		vec2 k = (UV - vec2(0.5, 0.94)) * vec2(1.0, -1.0) * own.w * up * (0.6 + 0.6 * splash);
		VERTEX = INV_VIEW_MATRIX[0].xyz * k.x * (1.0 + 0.35 * splash) + (INV_VIEW_MATRIX[1].xyz * 0.6 + vec3(0.0, 0.55, 0.0)) * k.y + INV_VIEW_MATRIX[2].xyz * 0.35;
	} else if (mode == FEATHER) {
		float since = clock - UV2.x;
		float life = clamp(since / 2.0, 0.0, 1.0);
		float swing = sin(since * 2.6 + COLOR.r * 20.0);
		vec3 c = VERTEX + vec3(swing * 0.7, -since * (1.1 + COLOR.g * 0.7) - since * since * 0.12, cos(since * 1.9 + COLOR.b * 20.0) * 0.4);
		c.y = max(c.y, 0.12);
		float turn = swing * 0.8 + COLOR.b * 6.3;
		vec2 k = (UV - 0.5) * UV2.y * step(0.0, since) * smoothstep(0.0, 0.12, since) * vec2(0.36, 1.0);
		// It rocks as it falls: now its face, now its edge.
		k.x *= 0.35 + 0.65 * abs(cos(since * 2.6 + COLOR.g * 9.0));
		k = vec2(cos(turn) * k.x - sin(turn) * k.y, sin(turn) * k.x + cos(turn) * k.y);
		VERTEX = c + INV_VIEW_MATRIX[0].xyz * k.x + INV_VIEW_MATRIX[1].xyz * k.y;
		own = vec4(life, COLOR.gba);
	}
}

void fragment() {
	vec3 col = flame.rgb;
	float a = 0.0;
	if (mode == GROUND) {
		float far = length(at) / 1.0;
		float worn = grain(at * 0.55) * 0.6 + grain(at * 1.7 + 7.0) * 0.4;
		vec2 p = at - ring.xy;
		float r = length(p);
		// Dark, ragged at the edge, deepest under the ring.
		float edge = ring.z * 1.5 + (worn - 0.5) * 3.0;
		float dark = ring.w * (1.0 - smoothstep(edge * 0.45, edge, r)) * smoothstep(0.0, 0.25, max(lit, ring.w - 0.2));
		float turn = mod(atan(p.x, p.y) - lay.x + 12.5664, 6.2832) / 6.2832;
		float passed = smoothstep(0.0, 0.03, lit * 1.04 - turn) * (1.0 - spent);
		float off = abs(r - ring.z + (worn - 0.5) * 0.5);
		float band = 1.0 - smoothstep(0.1, 1.5, off);
		dark = max(dark, passed * band * 0.75);
		col = night.rgb * 0.45;
		a = dark;
		float line = 1.0 - smoothstep(0.04 + worn * 0.12, 0.16 + worn * 0.24, off);
		col = mix(col, heat(0.36 + 0.42 * line * (0.6 + 0.4 * worn)), passed * line);
		a = max(a, passed * line * 0.95);
		// Where the cut went over it.
		if (lay.w > 0.0) {
			float cut = abs(at.y - lay.z + (worn - 0.5) * 0.5) / (0.08 + 0.26 * (1.0 - smoothstep(3.0, 15.0, abs(at.x))));
			float burn = 1.0 - smoothstep(0.35, 1.0, cut);
			float scorch = (1.0 - smoothstep(0.8, 3.0, cut)) * min(lay.w * 1.6, 1.0);
			col = mix(col, night.rgb * 0.45, step(a, scorch) * scorch);
			a = max(a, scorch * 0.7);
			col = mix(col, heat(0.25 + 0.75 * burn * lay.w), burn * min(lay.w * 2.0, 1.0));
			a = max(a, burn * min(lay.w * 2.0, 1.0));
		}
		a *= 1.0 - smoothstep(0.86, 1.0, max(abs(at.x), abs(at.y)) / 19.0);
	} else if (mode == CRACK) {
		float here = lit - at.y;
		float open = smoothstep(0.0, 1.2, here);
		float worn = grain(vec2(at.y * 2.3, at.x * 1.3 + own.r * 9.0));
		float x = abs(at.x) + (worn - 0.5) * 0.34;
		float w = max(fwidth(at.x), 0.0001);
		float glow = (1.0 - smoothstep(0.42 * open, 0.42 * open + 0.1 + w, x));
		float hot = clamp(1.0 - x / 0.42, 0.0, 1.0);
		float beat = 0.86 + 0.14 * sin(clock * 9.0 - at.y * 1.5);
		// Cooling, it falls back through crimson to black.
		col = heat(clamp((0.62 + hot * 0.55 + (1.0 - smoothstep(0.0, 1.6, here)) * 0.3) * beat - spent * 1.05, 0.0, 1.0));
		col = mix(col, pale.rgb, smoothstep(0.62, 1.0, hot) * (1.0 - spent) * 0.75);
		col = mix(night.rgb * 0.3, col, glow);
		a = (1.0 - smoothstep(0.7, 1.0, x)) * open * (1.0 - smoothstep(0.7, 1.0, spent));
		a = max(a * 0.72, a * glow);
	} else if (mode == WALL) {
		// Two rows of pointed tongues, each its own height, licking to and fro.
		float y = at.y;
		float t = clock;
		float f = -1.0;
		for (int i = 0; i < 2; i++) {
			float k = float(i);
			float u = at.x * (0.86 + 0.5 * k) + k * 3.7 + (grain(vec2(y * 1.7 - t * 2.6, at.x * 0.7 + k * 9.0)) - 0.5) * y * (1.5 - 0.4 * k);
			float n = floor(u);
			float high = (0.34 + 0.62 * dust(vec2(n + 11.0, 3.0 + k * 5.0))) * (0.82 + 0.18 * sin(t * (7.0 + 3.0 * dust(vec2(n, 9.0))) + n * 2.4)) * (1.0 - 0.34 * k);
			float x = abs(fract(u) - 0.5) * 2.0;
			// Broad at the foot, drawn to a point.
			f = max(f, (high * (1.0 - pow(x, 1.5)) + 0.13 - y) * (1.0 + 0.4 * k));
		}
		float w = fwidth(f);
		col = mix(crimson.rgb, scarlet.rgb, smoothstep(0.05, 0.05 + w, f));
		col = mix(col, flame.rgb, smoothstep(0.17, 0.17 + w, f));
		col = mix(col, gold.rgb, smoothstep(0.36, 0.36 + w, f));
		a = smoothstep(0.0, w, f) * step(0.02, own.b) * 0.95;
	} else if (mode == CARD) {
		// A crown of tongues thrown up by the strike, settling to one flame.
		float since = clock - own.x;
		float splash = exp(-since * 5.0);
		vec2 k = vec2(at.x - 0.5, 0.94 - at.y);
		float turn = atan(k.x, k.y + 0.02);
		float r = length(k);
		float t = clock * 2.6 + own.z * 17.0;
		float tongues = grain(vec2(turn * 3.4 + own.z * 31.0, r * 3.0 - t)) * 0.65 + grain(vec2(turn * 7.0 - own.z * 13.0, r * 6.0 - t * 1.7)) * 0.35;
		float body = mix(0.52 - abs(k.x) * 1.9 - k.y * 0.42, 0.74 - length(k * vec2(1.75, 1.05)) - smoothstep(1.0, 1.7, abs(turn)) * 0.2, splash);
		float f = body + (tongues - 0.5) * 0.9 - smoothstep(0.8, 0.94, k.y) - smoothstep(0.4, 0.5, abs(k.x)) - smoothstep(0.0, 0.055, -k.y);
		float w = fwidth(f);
		col = mix(crimson.rgb, scarlet.rgb, smoothstep(0.1, 0.1 + w + 0.03, f));
		col = mix(col, flame.rgb, smoothstep(0.22, 0.22 + w + 0.04, f));
		col = mix(col, gold.rgb, smoothstep(0.42, 0.42 + w + 0.05, f));
		col = mix(col, pale.rgb, smoothstep(0.5, 0.6 + w, f) * splash);
		a = smoothstep(0.02, 0.02 + w + 0.03, f) * 0.95;
	} else {
		// A feather of fire: a leaf round its shaft, gold at the edge, burning out from the tip.
		float y = 1.0 - at.y;
		float x = abs(at.x - 0.5) * 2.0;
		float wide = smoothstep(0.0, 0.4, y) * pow(max(1.0 - y, 0.0), 0.55) * 1.35;
		float w = max(fwidth(x), 0.0001);
		float cut = wide - x;
		a = smoothstep(-w * 0.5, w * 0.6, cut) * step(0.02, y);
		col = heat(0.4 + 0.35 * y + 0.1 * own.g);
		col = mix(col, gold.rgb, 1.0 - smoothstep(0.16, 0.16 + w * 1.4, cut));
		col = mix(col, pale.rgb, (1.0 - smoothstep(0.08, 0.08 + w * 1.4, x)) * 0.8);
		float left = 1.0 - y * 0.7 + grain(at * vec2(4.0, 9.0) + own.b * 9.0) * 0.5 - smoothstep(0.45, 1.0, own.r) * 1.6;
		col = mix(col, pale.rgb, 1.0 - smoothstep(0.04, 0.16, left));
		a *= smoothstep(0.0, 0.05, left);
	}
	a *= fade;
	if (a < 0.012) {
		discard;
	}
	ALBEDO = col;
	ALPHA = a;
}
